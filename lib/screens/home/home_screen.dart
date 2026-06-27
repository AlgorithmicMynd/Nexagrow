import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/product_provider.dart';
import '../../widgets/product_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final popularProducts = ref.watch(popularProductsProvider);

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: CustomScrollView(
        slivers: [
          // Announcement Bar — matches website marquee
          SliverToBoxAdapter(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.leaf700, AppColors.leaf600],
                ),
              ),
              child: const SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    SizedBox(width: 20),
                    _MarqueeText(text: '🌿 100% Organic Moringa'),
                    _MarqueeText(text: '🚚 Free Shipping on ₹1499+'),
                    _MarqueeText(text: '⚡ Shop Now & Save 10%'),
                    SizedBox(width: 20),
                  ],
                ),
              ),
            ),
          ),

          // App bar — matches website header style
          SliverAppBar(
            pinned: true,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Image.asset('assets/images/NG.png'),
            ),
            leadingWidth: 46,
            title: RichText(
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: 'Nexa Grow ',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.leaf800,
                    ),
                  ),
                  TextSpan(
                    text: 'Farms',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.leaf500,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search_outlined,
                    color: AppColors.leaf800, size: 22),
                onPressed: () => context.go('/search'),
              ),
              IconButton(
                icon: const Icon(Icons.favorite_border,
                    color: AppColors.leaf800, size: 22),
                onPressed: () => context.go('/wishlist'),
              ),
              const SizedBox(width: 8),
            ],
          ),

          // Hero banner — matches website hero section
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              height: 220,
              decoration: BoxDecoration(
                color: AppColors.leaf700,
                borderRadius: BorderRadius.circular(24),
                image: const DecorationImage(
                  image: AssetImage('assets/images/herosection.png'),
                  fit: BoxFit.cover,
                  opacity: 0.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.leaf800.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.5),
                          Colors.transparent,
                        ],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.leaf500,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            '🌿  Farm to Home',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Pure Organic\nMoringa & More',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.leaf500,
                            foregroundColor: Colors.white,
                            minimumSize: Size.zero,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30)),
                            elevation: 4,
                          ),
                          onPressed: () => context.go('/shop'),
                          child: const Text('Shop Now',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Benefits strip — matches website Benefits section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Row(
                children: [
                  Expanded(
                      child: _BenefitItem(
                          icon: Icons.eco_outlined, label: '100%\nOrganic')),
                  const SizedBox(width: 8),
                  Expanded(
                      child: _BenefitItem(
                          icon: Icons.local_shipping_outlined,
                          label: 'Farm\nto Home')),
                  const SizedBox(width: 8),
                  Expanded(
                      child: _BenefitItem(
                          icon: Icons.no_food_outlined,
                          label: 'No\nPreservatives')),
                  const SizedBox(width: 8),
                  Expanded(
                      child: _BenefitItem(
                          icon: Icons.favorite_border,
                          label: 'Rich in\nNutrients')),
                ],
              ),
            ),
          ),

          // Categories — matches website collection sections
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Shop by Category',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.leaf800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _CategoryChip(
                          label: 'Powders',
                          emoji: '🍃',
                          onTap: () => context.go('/shop?category=Powder'),
                        ),
                        _CategoryChip(
                          label: 'Supplements',
                          emoji: '💊',
                          onTap: () => context.go('/shop?category=Capsule'),
                        ),
                        _CategoryChip(
                          label: 'Oils & Care',
                          emoji: '🧴',
                          onTap: () => context.go('/shop?category=Oil'),
                        ),
                        _CategoryChip(
                          label: 'Tea & Wellness',
                          emoji: '☕',
                          onTap: () => context.go('/shop?category=Tea'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 28)),

          // Popular Products header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Popular Products',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.leaf800,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/shop'),
                    style: TextButton.styleFrom(
                        foregroundColor: AppColors.leaf600),
                    child: const Text(
                      'View All',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // Popular Products grid
          popularProducts.when(
            data: (products) => SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => ProductCard(product: products[i]),
                  childCount: products.take(6).length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
              ),
            ),
            loading: () => const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.leaf500),
                ),
              ),
            ),
            error: (_, __) => const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Products will appear once connected to the backend.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.leaf600),
                ),
              ),
            ),
          ),

          // "From Our Farms" banner — matches website AgricultureCollage section
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 32, 16, 0),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.leaf50,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.leaf100),
                image: const DecorationImage(
                  image: AssetImage('assets/images/farms-moringa-tree.png'),
                  fit: BoxFit.cover,
                  opacity: 0.1,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Text('🌾', style: TextStyle(fontSize: 32)),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'From Our Farms',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppColors.leaf800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'All Nexa Grow Farms products are sourced directly from our organic farms. No middlemen, no compromises.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.leaf700, fontSize: 14, height: 1.6),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _FarmBadge(label: 'Certified\nOrganic'),
                      const SizedBox(width: 12),
                      _FarmBadge(label: 'Direct\nSourcing'),
                      const SizedBox(width: 12),
                      _FarmBadge(label: 'Quality\nAssured'),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}

class _MarqueeText extends StatelessWidget {
  final String text;
  const _MarqueeText({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 32),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _BenefitItem extends StatelessWidget {
  final IconData icon;
  final String label;
  const _BenefitItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.leaf200),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.leaf600, size: 20),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.leaf800,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final String emoji;
  final VoidCallback onTap;
  const _CategoryChip(
      {required this.label, required this.emoji, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.leaf200),
          boxShadow: [
            BoxShadow(
              color: AppColors.leaf200.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.leaf800,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FarmBadge extends StatelessWidget {
  final String label;
  const _FarmBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.leaf500,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.leaf500.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          height: 1.2,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
