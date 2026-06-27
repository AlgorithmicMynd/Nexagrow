import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../core/models/product.dart';
import '../providers/cart_provider.dart';

class ProductCard extends ConsumerWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () =>
          context.go('/product/${product.id}?table=${product.productTable}'),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.leaf100, width: 1),
          boxShadow: [
            BoxShadow(
                color: AppColors.leaf200.withOpacity(0.2),
                blurRadius: 12,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product image
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      color: AppColors.leaf50,
                      child: product.image != null
                          ? CachedNetworkImage(
                              imageUrl: product.image!,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => const _ImagePlaceholder(),
                              errorWidget: (_, __, ___) =>
                                  const _ImagePlaceholder())
                          : const _ImagePlaceholder(),
                    ),
                    if (product.type == 'popular')
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.leaf500,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'BESTSELLER',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Product info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: AppColors.leaf900,
                          height: 1.2),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('₹${product.startingPrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                              color: AppColors.leaf700,
                              fontWeight: FontWeight.w900,
                              fontSize: 16)),
                      GestureDetector(
                        onTap: () async {
                          try {
                            await ref
                                .read(cartNotifierProvider.notifier)
                                .addToCart(
                                  productId: product.id,
                                  productTable: product.productTable,
                                  quantity: 1,
                                  selectedPricing: product.pricing.isNotEmpty
                                      ? product.pricing.first
                                      : null,
                                );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: const Text('Added to cart'),
                                      backgroundColor: AppColors.leaf600,
                                      behavior: SnackBarBehavior.floating,
                                      duration: const Duration(seconds: 1)));
                            }
                          } catch (e) {
                            if (context.mounted) context.go('/login');
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: AppColors.leaf500,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.add,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
        color: AppColors.leaf50,
        child: const Center(
            child: Icon(Icons.eco, color: AppColors.leaf300, size: 40)));
  }
}
