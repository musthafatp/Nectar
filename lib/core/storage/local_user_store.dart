import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/cart/domain/entities/cart_item.dart';
import '../../features/catalog/domain/entities/product.dart';

/// Persists Cart items, Favourite products (strictly scoped per signed-in
/// user ID), and selected City/Place across app closes and reopens.
class LocalUserStore {
  static const String _cartPrefix = 'nectar_cart_items_v1_';
  static const String _favouritesPrefix = 'nectar_favourite_items_v1_';
  static const String _profilePrefix = 'nectar_profile_v1_';
  static const String _locationKey = 'nectar_selected_location_v1';

  static LocalUserStore? instance;

  final SharedPreferences _prefs;

  const LocalUserStore(this._prefs);

  static Future<LocalUserStore> init() async {
    final prefs = await SharedPreferences.getInstance();
    final store = LocalUserStore(prefs);
    instance = store;
    return store;
  }

  String? _userKey(String prefix, String? userId) {
    final clean = userId?.trim() ?? '';
    if (clean.isEmpty) return null;
    return '$prefix$clean';
  }

  Map<String, CartItem> loadCart({String? userId}) {
    final key = _userKey(_cartPrefix, userId);
    if (key == null) return const {};
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const {};
      final result = <String, CartItem>{};
      for (final entry in decoded) {
        if (entry is Map<String, dynamic>) {
          final item = CartItem.fromJson(entry);
          if (item.product.id.isNotEmpty && item.quantity > 0) {
            result[item.product.id] = item;
          }
        }
      }
      return result;
    } catch (_) {
      return const {};
    }
  }

  Future<void> saveCart(
    Map<String, CartItem> items, {
    String? userId,
  }) async {
    final key = _userKey(_cartPrefix, userId);
    if (key == null) return;
    final payload = jsonEncode(
      items.values.map((item) => item.toJson()).toList(growable: false),
    );
    await _prefs.setString(key, payload);
  }

  List<Product> loadFavourites({String? userId}) {
    final key = _userKey(_favouritesPrefix, userId);
    if (key == null) return const [];
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .where((p) => p.id.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveFavourites(
    List<Product> items, {
    String? userId,
  }) async {
    final key = _userKey(_favouritesPrefix, userId);
    if (key == null) return;
    final payload = jsonEncode(
      items.map((item) => item.toJson()).toList(growable: false),
    );
    await _prefs.setString(key, payload);
  }

  ({String city, String place, String postalCode})? loadLocation() {
    final raw = _prefs.getString(_locationKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final city = decoded['city']?.toString().trim() ?? '';
      if (city.isEmpty) return null;
      return (
        city: city,
        place: decoded['place']?.toString().trim() ?? '',
        postalCode: decoded['postalCode']?.toString().trim() ?? '',
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLocation({
    required String city,
    String place = '',
    String postalCode = '',
  }) async {
    final payload = jsonEncode({
      'city': city,
      'place': place,
      'postalCode': postalCode,
    });
    await _prefs.setString(_locationKey, payload);
  }

  ({String? name, String? phone, String? photoPath}) loadProfile(
    String userId,
  ) {
    final key = _userKey(_profilePrefix, userId);
    if (key == null) return (name: null, phone: null, photoPath: null);
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      return (name: null, phone: null, photoPath: null);
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return (name: null, phone: null, photoPath: null);
      }
      return (
        name: decoded['name']?.toString(),
        phone: decoded['phone']?.toString(),
        photoPath: decoded['photoPath']?.toString(),
      );
    } catch (_) {
      return (name: null, phone: null, photoPath: null);
    }
  }

  Future<void> saveProfile(
    String userId, {
    String? name,
    String? phone,
    String? photoPath,
    bool clearPhoto = false,
  }) async {
    final key = _userKey(_profilePrefix, userId);
    if (key == null) return;
    final existing = loadProfile(userId);
    final payload = jsonEncode({
      if ((name ?? existing.name)?.trim().isNotEmpty == true)
        'name': (name ?? existing.name)!.trim(),
      if ((phone ?? existing.phone)?.trim().isNotEmpty == true)
        'phone': (phone ?? existing.phone)!.trim(),
      if (!clearPhoto &&
          (photoPath ?? existing.photoPath)?.trim().isNotEmpty == true)
        'photoPath': (photoPath ?? existing.photoPath)!.trim(),
    });
    await _prefs.setString(key, payload);
  }
}
