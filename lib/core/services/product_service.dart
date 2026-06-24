import '../models/product.dart';
import 'api_service.dart';

class ProductService {
  static Future<List<Product>> getProducts({String? type}) async {
    final data = await ApiService.getList('/api/product');
    final products = data.map((e) => Product.fromJson(e)).toList();
    if (type != null) {
      return products.where((p) => p.type == type).toList();
    }
    return products;
  }

  static Future<List<Product>> getNamkeen({String? type}) async {
    final data = await ApiService.getList('/api/namkeen');
    final products = data
        .map((e) => Product.fromJson({...e, 'productTable': 'namkeen'}))
        .toList();
    if (type != null) {
      return products.where((p) => p.type == type).toList();
    }
    return products;
  }

  static Future<List<Product>> getBoxes() async {
    final data = await ApiService.getList('/api/box');
    return data
        .map((e) => Product.fromJson({...e, 'productTable': 'boxes'}))
        .toList();
  }

  static Future<Product?> getProductById(String id, String table) async {
    final path = table == 'namkeen'
        ? '/api/namkeen/$id'
        : table == 'boxes'
            ? '/api/box/$id'
            : '/api/product/$id';
    final data = await ApiService.getMap(path);
    return Product.fromJson({...data, 'productTable': table});
  }

  static Future<List<Product>> searchProducts(String query) async {
    final q = query.toLowerCase();
    final all = await Future.wait([getProducts(), getNamkeen(), getBoxes()]);
    return all
        .expand((list) => list)
        .where((p) => p.name.toLowerCase().contains(q))
        .toList();
  }

  static Future<List<Product>> getAllProducts() async {
    final all = await Future.wait([getProducts(), getNamkeen(), getBoxes()]);
    return all.expand((list) => list).toList();
  }
}
