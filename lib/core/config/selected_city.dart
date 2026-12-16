import 'dart:async';

import 'package:flutter/foundation.dart';

import '../storage/local_user_store.dart';

/// Shared selected delivery city + auto-detected postal place label shown in Home
/// header and updated from either Home's City Picker or the Address Details panel.
abstract final class SelectedCityStore {
  static const List<String> cities = [
    'Dhaka',
    'Chittagong',
    'Sylhet',
    'Rajshahi',
    'Khulna',
    'Mumbai',
    'Bengaluru',
    'Delhi',
    'Kochi',
    'Dubai',
  ];

  static String _city = 'Dhaka';
  static String _place = '';
  static String _postalCode = '';
  static LocalUserStore? _localStore;

  static String get currentCity => _city;
  static String get currentPlace => _place;
  static String get currentPostalCode => _postalCode;

  static final ValueNotifier<String> locationLabel = ValueNotifier<String>(
    'Dhaka',
  );

  /// Binds [store] at startup and restores any previously saved location.
  static void attachStore(LocalUserStore store) {
    _localStore = store;
    final saved = store.loadLocation();
    if (saved == null) return;
    _city = saved.city;
    _place = saved.place;
    _postalCode = saved.postalCode;
    locationLabel.value = _formatLabel();
  }

  static void update({
    required String city,
    String? place,
    String? postalCode,
  }) {
    final trimmedCity = city.trim();
    if (trimmedCity.isNotEmpty) _city = trimmedCity;

    if (place != null) {
      _place = place.trim();
    } else {
      _place = '';
    }

    if (postalCode != null) {
      _postalCode = postalCode.trim();
    }

    locationLabel.value = _formatLabel();

    final store = _localStore;
    if (store != null) {
      unawaited(
        store.saveLocation(
          city: _city,
          place: _place,
          postalCode: _postalCode,
        ),
      );
    }
  }

  static String _formatLabel() {
    if (_place.isNotEmpty && _place.toLowerCase() != _city.toLowerCase()) {
      return '$_place, $_city';
    }
    return _city;
  }

  @visibleForTesting
  static void resetForTest() {
    _localStore = null;
    _city = 'Dhaka';
    _place = '';
    _postalCode = '';
    locationLabel.value = 'Dhaka';
  }
}
