import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/models/product.dart';
import '../../providers/product_provider.dart';
import '../../providers/cart_provider.dart';
import '../../core/services/wishlist_service.dart';
import '../../widgets/product_card.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _selectedPricingIndex = 0;
  bool _wishlisted = false;
  bool _wishlistLoading = false;

  @override
  void initState() {
    super.initState();
    _checkWishlist();
  }

  Future<void> _checkWishlist() async {
    final result = await WishlistService.isWishlisted(widget.productId);
    if (mounted) setState(() => _wishlisted = result);
  }

  Future<void> _toggleWishlist() async {
    setState(() => _wishlistLoading = true);
    await WishlistService.toggleWishlist(widget.productId);
    final result = await WishlistService.isWishlisted(widget.productId);
    if (mounted)
      setState(() {
        _wishlisted = result;
        _wishlistLoading = false;
      });
  }

  @override
  Widget build(BuildContext context) {
    final table =
        GoRouterState.of(context).uri.queryParameters['table'] ?? 'products';
    final productAsync =
        ref.watch(productDetailProvider((widget.productId, table)));
    final relatedAsync = ref.watch(productsProvider);

    return productAsync.when(
      data: (product) {
        if (product == null) {
          return const Scaffold(body: Center(child: Text('Product not found')));
        }
        final selectedPricing = product.pricing.isNotEmpty
            ? product.pricing[_selectedPricingIndex]
            : null;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: CustomScrollView(
            slivers: [
              // Hero image app bar
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                actions: [
                  IconButton(
                    icon: _wishlistLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : Icon(
                            _wishlisted
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: _wishlisted ? Colors.red : Colors.white),
                    onPressed: _wishlistLoading ? null : _toggleWishlist,
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: product.image != null
                      ? CachedNetworkImage(
                          imageUrl: product.image!, fit: BoxFit.cover)
                      : Container(
                          color: AppColors.leaf100,
                          child: const Center(
                              child: Icon(Icons.eco,
                                  size: 80, color: AppColors.leaf300)),
                        ),
                ),
              ),

              // Product details
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name
                      Text(product.name,
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary)),
                      const SizedBox(height: 8),

                      // Description
                      if (product.description != null) ...[
                        Text(product.description!,
                            style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 15,
                                height: 1.5)),
                        const SizedBox(height: 20),
                      ],

                      // Size selector
                      if (product.pricing.isNotEmpty) ...[
                        const Text(AppStrings.selectSize,
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: product.pricing.asMap().entries.map((e) {
                            final selected = e.key == _selectedPricingIndex;
                            return ChoiceChip(
                              label: Text(
                                  '${e.value.displayLabel} - ₹${e.value.price.toStringAsFixed(0)}'),
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _selectedPricingIndex = e.key),
                              selectedColor: AppColors.leaf200,
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        // Price display
                        Row(
                          children: [
                            Text(
                              selectedPricing != null
                                  ? '₹${selectedPricing.price.toStringAsFixed(0)}'
                                  : '₹${product.startingPrice.toStringAsFixed(0)}',
                              style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '₹${((selectedPricing?.price ?? product.startingPrice) * 1.2).toStringAsFixed(0)}',
                              style: const TextStyle(
                                  fontSize: 16,
                                  color: AppColors.textLight,
                                  decoration: TextDecoration.lineThrough),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                  color: AppColors.success,
                                  borderRadius: BorderRadius.circular(8)),
                              child: const Text('17% OFF',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),

                      // Key benefits
                      const Text('Key Benefits',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary)),
                      const SizedBox(height: 12),
                      ...[
                        ('100% Organic', Icons.eco),
                        ('Farm to Home', Icons.agriculture),
                        ('No Artificial Preservatives', Icons.no_food),
                        ('Rich in Nutrients', Icons.favorite_border),
                      ].map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(children: [
                              Icon(item.$2, size: 16, color: AppColors.primary),
                              const SizedBox(width: 8),
                              Text(item.$1,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 14)),
                            ]),
                          )),

                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),

                      // Customer Reviews Section
                      const _ReviewsSection(),

                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),

                      // You might also like
                      const Text('You Might Also Like',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary)),
                      const SizedBox(height: 12),
                      relatedAsync.when(
                        data: (allProducts) {
                          final related = allProducts
                              .where((p) => p.id != widget.productId)
                              .take(6)
                              .toList();
                          if (related.isEmpty) return const SizedBox.shrink();
                          return SizedBox(
                            height: 230,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: related.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (_, i) => SizedBox(
                                  width: 160,
                                  child: ProductCard(product: related[i])),
                            ),
                          );
                        },
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (_, __) => const SizedBox.shrink(),
                      ),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _wishlistLoading ? null : _toggleWishlist,
                      icon: Icon(
                          _wishlisted ? Icons.favorite : Icons.favorite_border,
                          color: AppColors.primary),
                      label: Text(_wishlisted ? 'Saved' : 'Wishlist'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        try {
                          await ref
                              .read(cartNotifierProvider.notifier)
                              .addToCart(
                                productId: product.id,
                                productTable: product.productTable,
                                quantity: 1,
                                selectedPricing: selectedPricing,
                              );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Added to cart!'),
                                  backgroundColor: AppColors.success),
                            );
                          }
                        } catch (_) {
                          if (context.mounted) context.go('/login');
                        }
                      },
                      icon: const Icon(Icons.shopping_cart_outlined, size: 18),
                      label: const Text(AppStrings.addToCart),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }
}

// Static review section with sample data (integrate with real reviews API when ready)
class _ReviewsSection extends StatelessWidget {
  const _ReviewsSection();

  @override
  Widget build(BuildContext context) {
    const reviews = [
      (
        name: 'Priya S.',
        rating: 5,
        text:
            'Amazing quality! The moringa powder is very fresh and has a great taste.',
        date: '2 weeks ago'
      ),
      (
        name: 'Rahul M.',
        rating: 4,
        text: 'Good product, fast delivery. Will buy again!',
        date: '1 month ago'
      ),
      (
        name: 'Anita K.',
        rating: 5,
        text: 'Pure organic product. Noticed improvements in energy levels.',
        date: '1 month ago'
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          const Text('Customer Reviews',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary)),
          const Spacer(),
          Row(
              children: List.generate(
                  5,
                  (i) => const Icon(Icons.star,
                      size: 14, color: AppColors.warning))),
          const SizedBox(width: 4),
          const Text('4.8 (42)',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ]),
        const SizedBox(height: 12),
        ...reviews.map((r) => _ReviewCard(
            name: r.name, rating: r.rating, text: r.text, date: r.date)),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final String name, text, date;
  final int rating;
  const _ReviewCard(
      {required this.name,
      required this.rating,
      required this.text,
      required this.date});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.leaf100),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.leaf100,
              child: Text(name[0],
                  style: const TextStyle(
                      color: AppColors.primary, fontWeight: FontWeight.bold))),
          const SizedBox(width: 8),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13)),
                Row(children: [
                  ...List.generate(
                      rating,
                      (_) => const Icon(Icons.star,
                          size: 12, color: AppColors.warning)),
                  ...List.generate(
                      5 - rating,
                      (_) => const Icon(Icons.star_border,
                          size: 12, color: AppColors.warning)),
                ]),
              ])),
          Text(date,
              style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
        ]),
        const SizedBox(height: 8),
        Text(text,
            style: const TextStyle(
                fontSize: 13, color: AppColors.textSecondary, height: 1.4)),
      ]),
    );
  }
}
