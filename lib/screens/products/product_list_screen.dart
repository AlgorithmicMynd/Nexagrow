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
    final routeCategory = GoRouterState.of(context).uri.queryParameters['category'];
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
    final products = ref.watch(
      _selectedCategory == 'Namkeen'
          ? namkeenProvider
          : _selectedCategory == 'Gift Boxes'
              ? boxesProvider
              : productsProvider,
    );

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          _selectedCategory == 'All' ? 'Shop' : _selectedCategory,
          style: const TextStyle(color: AppColors.leaf800, fontWeight: FontWeight.bold),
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
          // Category filter tabs — Sweets removed (use Sawamani screen instead)
          Container(
            height: 52,
            color: Colors.white,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: ['All', 'Moringa', 'Namkeen', 'Gift Boxes'].map((cat) {
                final selected = cat == _selectedCategory;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.leaf500 : AppColors.leaf50,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? AppColors.leaf500 : AppColors.leaf200,
                      ),
                    ),
                    child: Text(
                      cat,
                      style: TextStyle(
                        color: selected ? Colors.white : AppColors.leaf700,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 1, color: AppColors.leaf200),
          Expanded(
            child: products.when(
              data: (list) {
                // Moringa shows all items from the products table (they are all moringa-type)
                final filtered = _selectedCategory == 'Moringa'
                    ? list.where((p) => p.productTable == 'products').toList()
                    : list;
                if (filtered.isEmpty) {
                  return Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Text('🌿', style: TextStyle(fontSize: 48)),
                      const SizedBox(height: 12),
                      Text(
                        'No products in $_selectedCategory yet',
                        style: const TextStyle(color: AppColors.leaf600, fontWeight: FontWeight.w500),
                      ),
                    ]),
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) => ProductCard(product: filtered[i]),
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.leaf500),
              ),
              error: (_, __) => const Center(
                child: Text(
                  'Products will appear once the backend is connected.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.leaf600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
