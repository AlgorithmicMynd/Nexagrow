import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/product_provider.dart';
import '../../widgets/product_card.dart';

class ProductListScreen extends ConsumerWidget {
  final String? initialCategory;
  const ProductListScreen({super.key, this.initialCategory});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Read category from route query params or constructor
    final routeCategory =
        GoRouterState.of(context).uri.queryParameters['category'];
    final startCategory = initialCategory ?? routeCategory ?? 'All';

    return _ProductListView(startCategory: startCategory);
  }
}

class _ProductListView extends ConsumerStatefulWidget {
  final String startCategory;
  const _ProductListView({required this.startCategory});

  @override
  ConsumerState<_ProductListView> createState() => _ProductListViewState();
}

class _ProductListViewState extends ConsumerState<_ProductListView> {
  late String _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.startCategory;
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider);

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          _selectedCategory == 'All' ? 'Shop All' : _selectedCategory,
          style: const TextStyle(
              color: AppColors.leaf800, fontWeight: FontWeight.w800),
        ),
        iconTheme: const IconThemeData(color: AppColors.leaf800),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_outlined),
            onPressed: () => context.go('/search'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Wellness Category filter tabs
          Container(
            height: 60,
            color: Colors.white,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              children: [
                'All',
                'Powders',
                'Supplements',
                'Oils & Care',
                'Tea & Wellness'
              ].map((cat) {
                final selected = cat == _selectedCategory;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 10),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.leaf500 : Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: selected ? AppColors.leaf500 : AppColors.leaf200,
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: AppColors.leaf500.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              )
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        cat,
                        style: TextStyle(
                          color: selected ? Colors.white : AppColors.leaf700,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 1, color: AppColors.leaf100),
          Expanded(
            child: products.when(
              data: (list) {
                // Filter logic for new wellness categories
                // Currently matching by name/type as a placeholder
                final filtered = _selectedCategory == 'All'
                    ? list
                    : list.where((p) {
                        final name = p.name.toLowerCase();
                        final type = p.type.toLowerCase();
                        switch (_selectedCategory) {
                          case 'Powders':
                            return name.contains('powder');
                          case 'Supplements':
                            return type.contains('capsule') ||
                                name.contains('tablet');
                          case 'Oils & Care':
                            return type.contains('oil') ||
                                name.contains('lotion') ||
                                name.contains('paste');
                          case 'Tea & Wellness':
                            return name.contains('tea') ||
                                name.contains('infusion');
                          default:
                            return true;
                        }
                      }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Text('🍃', style: TextStyle(fontSize: 48)),
                      const SizedBox(height: 12),
                      Text(
                        'No products in $_selectedCategory yet',
                        style: const TextStyle(
                            color: AppColors.leaf600,
                            fontWeight: FontWeight.bold),
                      ),
                    ]),
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) => ProductCard(product: filtered[i]),
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.leaf500),
              ),
              error: (_, __) => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'Your Moringa collection will appear here once connected.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.leaf600, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
