import 'package:shared_preferences/shared_preferences.dart';

/// Wishlist stored locally on-device via SharedPreferences.
/// Persists across app sessions without requiring a server round-trip.
class WishlistService {
  static const _key = 'nexagrow_wishlist';

  static Future<List<String>> getWishlistIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }

  static Future<void> addToWishlist(String productId) async {
    final ids = await getWishlistIds();
    if (ids.contains(productId)) return;
    ids.add(productId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, ids);
  }

  static Future<void> removeFromWishlist(String productId) async {
    final ids = await getWishlistIds();
    ids.remove(productId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, ids);
  }

  static Future<void> toggleWishlist(String productId) async {
    final ids = await getWishlistIds();
    if (ids.contains(productId)) {
      await removeFromWishlist(productId);
    } else {
      await addToWishlist(productId);
    }
  }

  static Future<bool> isWishlisted(String productId) async {
    final ids = await getWishlistIds();
    return ids.contains(productId);
  }

  static Future<void> clearWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
