import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/models/product.dart';
import '../../core/services/product_service.dart';
import '../../core/services/wishlist_service.dart';
import '../../providers/cart_provider.dart';

// ── Providers ────────────────────────────────────────────────────────────────

final wishlistIdsProvider =
    StateNotifierProvider<WishlistNotifier, AsyncValue<List<String>>>(
        (ref) => WishlistNotifier());

class WishlistNotifier extends StateNotifier<AsyncValue<List<String>>> {
  WishlistNotifier() : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(WishlistService.getWishlistIds);
  }

  Future<void> remove(String productId) async {
    await WishlistService.removeFromWishlist(productId);
    await _load();
  }

  Future<void> toggle(String productId) async {
    await WishlistService.toggleWishlist(productId);
    await _load();
  }

  void refresh() => _load();
}

final wishlistProductsProvider =
    FutureProvider.autoDispose<List<Product>>((ref) async {
  final idsAsync = ref.watch(wishlistIdsProvider);
  final ids = idsAsync.value ?? [];
  if (ids.isEmpty) return [];

  final results = <Product>[];
  for (final id in ids) {
    // Try each table; the product might be in products, namkeen, or boxes
    for (final table in ['products', 'namkeen', 'boxes']) {
      try {
        final p = await ProductService.getProductById(id, table);
        if (p != null) {
          results.add(p);
          break;
        }
      } catch (_) {}
    }
  }
  return results;
});

// ── Screen ───────────────────────────────────────────────────────────────────

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idsAsync = ref.watch(wishlistIdsProvider);
    final productsAsync = ref.watch(wishlistProductsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: idsAsync.when(
          data: (ids) => Text('Wishlist (${ids.length})'),
          loading: () => const Text('Wishlist'),
          error: (_, __) => const Text('Wishlist'),
        ),
        actions: [
          if (idsAsync.value?.isNotEmpty == true)
            TextButton(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Clear Wishlist'),
                    content: const Text('Remove all saved items?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel')),
                      TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Clear',
                              style: TextStyle(color: AppColors.error))),
                    ],
                  ),
                );
                if (confirm == true) {
                  final ids = ref.read(wishlistIdsProvider).value ?? [];
                  for (final id in ids) {
                    await WishlistService.removeFromWishlist(id);
                  }
                  ref.read(wishlistIdsProvider.notifier).refresh();
                }
              },
              child: const Text('Clear all',
                  style: TextStyle(color: AppColors.error, fontSize: 13)),
            ),
        ],
      ),
      body: idsAsync.when(
        data: (ids) {
          if (ids.isEmpty) {
            return Center(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.favorite_border_rounded,
                        size: 80, color: AppColors.leaf300),
                    const SizedBox(height: 16),
                    const Text('Your wishlist is empty',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    const Text('Save items you love to find them easily later',
                        style:
                            TextStyle(color: AppColors.textLight, fontSize: 14),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 28),
                    ElevatedButton.icon(
                      onPressed: () => context.go('/shop'),
                      icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                      label: const Text(AppStrings.continueShopping),
                    ),
                  ]),
            );
          }

          return productsAsync.when(
            data: (products) => GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: products.length,
              itemBuilder: (_, i) => _WishlistCard(
                product: products[i],
                onRemove: () => ref
                    .read(wishlistIdsProvider.notifier)
                    .remove(products[i].id),
              ),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error loading items: $e')),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _WishlistCard extends ConsumerWidget {
  final Product product;
  final VoidCallback onRemove;
  const _WishlistCard({required this.product, required this.onRemove});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pricing = product.pricing.isNotEmpty ? product.pricing.first : null;
    final price = pricing?.price ?? 0.0;
    final label = pricing != null ? '${pricing.quantity}${pricing.unit}' : '';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product image
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                product.image != null
                    ? CachedNetworkImage(
                        imageUrl: product.image!,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => _placeholder())
                    : _placeholder(),
                // Remove from wishlist button
                Positioned(
                  top: 6,
                  right: 6,
                  child: GestureDetector(
                    onTap: onRemove,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                          color: Colors.white, shape: BoxShape.circle),
                      child: const Icon(Icons.favorite_rounded,
                          color: Colors.red, size: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Product info
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                if (label.isNotEmpty)
                  Text(label,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textLight)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text('₹${price.toStringAsFixed(0)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppColors.primary)),
                    const Spacer(),
                    _AddToCartButton(product: product, ref: ref),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() => Container(
      color: AppColors.leaf50,
      child:
          const Icon(Icons.eco_outlined, color: AppColors.leaf300, size: 48));
}

class _AddToCartButton extends StatefulWidget {
  final Product product;
  final WidgetRef ref;
  const _AddToCartButton({required this.product, required this.ref});

  @override
  State<_AddToCartButton> createState() => _AddToCartButtonState();
}

class _AddToCartButtonState extends State<_AddToCartButton> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      child: _loading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2))
          : IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
              icon: const Icon(Icons.add_shopping_cart_outlined,
                  size: 18, color: AppColors.primary),
              onPressed: () async {
                setState(() => _loading = true);
                try {
                  final pricing = widget.product.pricing.isNotEmpty
                      ? widget.product.pricing.first
                      : null;
                  await widget.ref
                      .read(cartNotifierProvider.notifier)
                      .addToCart(
                        productId: widget.product.id,
                        productTable: widget.product.productTable,
                        quantity: 1,
                        selectedPricing: pricing,
                      );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Added to cart'),
                        backgroundColor: AppColors.success,
                        duration: Duration(seconds: 2)));
                  }
                } catch (e) {
                  if (context.mounted)
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('Error: $e'),
                        backgroundColor: AppColors.error));
                } finally {
                  if (mounted) setState(() => _loading = false);
                }
              },
            ),
    );
  }
}
