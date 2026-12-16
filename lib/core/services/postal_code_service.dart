import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class PostalPlaceResult {
  final String place;
  final String city;
  final String? state;
  final String? country;

  const PostalPlaceResult({
    required this.place,
    required this.city,
    this.state,
    this.country,
  });

  String get displayPlace {
    final parts = <String>[];
    if (place.trim().isNotEmpty) parts.add(place.trim());
    if (city.trim().isNotEmpty &&
        city.trim().toLowerCase() != place.trim().toLowerCase()) {
      parts.add(city.trim());
    }
    if (state != null &&
        state!.trim().isNotEmpty &&
        state!.trim().toLowerCase() != city.trim().toLowerCase()) {
      parts.add(state!.trim());
    }
    return parts.join(', ');
  }
}

/// Resolves postal / PIN codes into locality (`place`) and `city`.
///
/// Uses instant local entries for common codes, then queries live postal
/// lookup endpoints (India Post PIN API for 6-digit codes, OpenStreetMap
/// Nominatim globally) with a short timeout and graceful offline fallback.
class PostalCodeService {
  final http.Client _client;

  PostalCodeService({http.Client? client}) : _client = client ?? http.Client();

  static const Map<String, PostalPlaceResult> _offlineCache = {
    '1212': PostalPlaceResult(
      place: 'Banasree',
      city: 'Dhaka',
      country: 'Bangladesh',
    ),
    '1205': PostalPlaceResult(
      place: 'Dhanmondi',
      city: 'Dhaka',
      country: 'Bangladesh',
    ),
    '1230': PostalPlaceResult(
      place: 'Uttara',
      city: 'Dhaka',
      country: 'Bangladesh',
    ),
    '1213': PostalPlaceResult(
      place: 'Banani',
      city: 'Dhaka',
      country: 'Bangladesh',
    ),
    '4000': PostalPlaceResult(
      place: 'Chawkbazar',
      city: 'Chittagong',
      country: 'Bangladesh',
    ),
    '3100': PostalPlaceResult(
      place: 'Zindabazar',
      city: 'Sylhet',
      country: 'Bangladesh',
    ),
    '400001': PostalPlaceResult(
      place: 'Fort',
      city: 'Mumbai',
      state: 'Maharashtra',
      country: 'India',
    ),
    '560001': PostalPlaceResult(
      place: 'MG Road',
      city: 'Bengaluru',
      state: 'Karnataka',
      country: 'India',
    ),
    '110001': PostalPlaceResult(
      place: 'Connaught Place',
      city: 'Delhi',
      state: 'Delhi',
      country: 'India',
    ),
    '682001': PostalPlaceResult(
      place: 'Fort Kochi',
      city: 'Kochi',
      state: 'Kerala',
      country: 'India',
    ),
  };

  /// Synchronous lookup from the built-in common postal cache (useful for
  /// instant feedback and zero-latency tests).
  static PostalPlaceResult? lookupQuick(String rawCode) {
    final code = rawCode.trim().toUpperCase();
    return _offlineCache[code];
  }

  /// Resolves [rawCode] asynchronously. Returns `null` when unknown or offline.
  Future<PostalPlaceResult?> lookup(String rawCode) async {
    final code = rawCode.trim();
    if (code.length < 4) return null;

    final cached = lookupQuick(code);
    if (cached != null) return cached;

    if (RegExp(r'^\d{6}$').hasMatch(code)) {
      final indiaResult = await _lookupIndiaPin(code);
      if (indiaResult != null) return indiaResult;
    }

    return _lookupNominatim(code);
  }

  Future<PostalPlaceResult?> _lookupIndiaPin(String pin) async {
    try {
      final uri = Uri.parse('https://api.postalpincode.in/pincode/$pin');
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 5));
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! List || decoded.isEmpty) return null;
      final first = decoded.first;
      if (first is! Map<String, dynamic>) return null;
      if (first['Status'] != 'Success') return null;

      final offices = first['PostOffice'];
      if (offices is! List || offices.isEmpty) return null;
      final office = offices.first;
      if (office is! Map<String, dynamic>) return null;

      final name = (office['Name'] as String? ?? '').trim();
      final block = (office['Block'] as String? ?? '').trim();
      final district = (office['District'] as String? ?? '').trim();
      final state = (office['State'] as String? ?? '').trim();

      final city = _normalizeIndianCity(
        district: district,
        division: (office['Division'] as String? ?? '').trim(),
        block: block,
      );
      final place = name.isNotEmpty ? name : block;
      if (place.isEmpty && city.isEmpty) return null;

      return PostalPlaceResult(
        place: place.isNotEmpty ? place : city,
        city: city.isNotEmpty ? city : place,
        state: state.isEmpty ? null : state,
        country: 'India',
      );
    } catch (_) {
      return null;
    }
  }

  Future<PostalPlaceResult?> _lookupNominatim(String code) async {
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
        'postalcode': code,
        'format': 'json',
        'addressdetails': '1',
        'limit': '1',
      });
      final response = await _client
          .get(
            uri,
            headers: const {'User-Agent': 'NectarGroceryApp/1.0'},
          )
          .timeout(const Duration(seconds: 5));
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! List || decoded.isEmpty) return null;
      final first = decoded.first;
      if (first is! Map<String, dynamic>) return null;

      final address = first['address'];
      if (address is! Map<String, dynamic>) return null;

      String pick(List<String> keys) {
        for (final key in keys) {
          final value = address[key]?.toString().trim() ?? '';
          if (value.isNotEmpty) return value;
        }
        return '';
      }

      final city = pick([
        'city',
        'town',
        'municipality',
        'state_district',
        'county',
      ]);
      final place = pick([
        'suburb',
        'neighbourhood',
        'quarter',
        'village',
        'hamlet',
        'city_district',
        'town',
        'city',
      ]);
      final state = pick(['state']);
      final country = pick(['country']);

      if (place.isEmpty && city.isEmpty) return null;
      return PostalPlaceResult(
        place: place.isNotEmpty ? place : city,
        city: city.isNotEmpty ? city : place,
        state: state.isEmpty ? null : state,
        country: country.isEmpty ? null : country,
      );
    } catch (_) {
      return null;
    }
  }

  String _normalizeIndianCity({
    required String district,
    required String division,
    required String block,
  }) {
    final candidates = [district, division, block];
    for (final raw in candidates) {
      if (raw.isEmpty || raw.toLowerCase() == 'na') continue;
      if (raw.toLowerCase().contains('ernakulam') ||
          division.toLowerCase().contains('ernakulam')) {
        return 'Kochi';
      }
      if (raw.toLowerCase().contains('bangalore') ||
          raw.toLowerCase().contains('bengaluru')) {
        return 'Bengaluru';
      }
      if (raw.toLowerCase().contains('mumbai')) return 'Mumbai';
      if (raw.toLowerCase().contains('delhi')) return 'Delhi';
      return raw;
    }
    return '';
  }
}
