import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/models/product.dart';
import '../core/services/product_service.dart';

final productsProvider = FutureProvider.autoDispose<List<Product>>(
    (ref) => ProductService.getProducts());

final popularProductsProvider = FutureProvider.autoDispose<List<Product>>(
  (ref) => ProductService.getProducts(type: 'popular'),
);

final namkeenProvider = FutureProvider.autoDispose<List<Product>>(
  (ref) => ProductService.getNamkeen(),
);

final boxesProvider = FutureProvider.autoDispose<List<Product>>(
  (ref) => ProductService.getBoxes(),
);

final productDetailProvider =
    FutureProvider.autoDispose.family<Product?, (String, String)>(
  (ref, args) => ProductService.getProductById(args.$1, args.$2),
);

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = FutureProvider.autoDispose<List<Product>>((ref) {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return Future.value([]);
  return ProductService.searchProducts(query);
});
