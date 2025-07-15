import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:leaf_em/models/address_form_data.dart';

class GeocodingService {
  static const String _baseUrl = 'https://nominatim.openstreetmap.org';
  static const String _userAgent = 'LeafemFlutter/1.0 (contact@leafem.com)';

  final Dio _dio = Dio();
  Timer? _searchDebounceTimer;

  GeocodingService() {
    _dio.options.headers['User-Agent'] = _userAgent;
    _dio.options.headers['Accept'] = 'application/json';
  }

  /// Get current location with permission handling
  Future<LatLng?> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw LocationException('Location services are disabled');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw LocationException('Location permission denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw LocationException('Location permission permanently denied');
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      return LatLng(position.latitude, position.longitude);
    } catch (e) {
      if (e is LocationException) {
        rethrow;
      }
      throw LocationException(
        'Failed to get current location: ${e.toString()}',
      );
    }
  }

  /// Search for address suggestions
  Future<List<AddressSuggestion>> searchAddressSuggestions(String query) async {
    if (query.isEmpty) return [];

    final completer = Completer<List<AddressSuggestion>>();

    // Cancel previous timer
    _searchDebounceTimer?.cancel();

    // Set new timer for debounced search
    _searchDebounceTimer = Timer(Duration(milliseconds: 500), () async {
      try {
        final url =
            '$_baseUrl/search?format=jsonv2&q=${Uri.encodeQueryComponent(query)}&addressdetails=1&limit=5&countrycodes=us';
        final response = await _dio.get(url);

        if (response.statusCode == 200) {
          final data = response.data as List;
          final suggestions =
              data.map((item) => AddressSuggestion.fromJson(item)).toList();
          completer.complete(suggestions);
        } else {
          completer.completeError('Failed to search suggestions');
        }
      } catch (e) {
        completer.completeError('Error searching suggestions: $e');
      }
    });

    return completer.future;
  }

  /// Reverse geocode coordinates to address
  Future<AddressFormData> reverseGeocode(LatLng position) async {
    try {
      final url =
          '$_baseUrl/reverse?format=jsonv2&lat=${position.latitude}&lon=${position.longitude}&zoom=18&addressdetails=1';
      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        final data = response.data;
        final addressDetails = data['address'] ?? {};

        return AddressFormData(
          fullAddress: data['display_name'] ?? 'Unknown address',
          street1: _buildStreetAddress(addressDetails),
          street2: _extractAddressComponent(addressDetails, [
            'neighbourhood',
            'suburb',
            'district',
            'quarter',
          ]),
          city: _extractAddressComponent(addressDetails, [
            'city',
            'town',
            'village',
            'municipality',
          ]),
          state: _extractAddressComponent(addressDetails, ['state']),
          zipCode: _extractAddressComponent(addressDetails, ['postcode']),
          apartmentNumber: _extractApartmentNumber(addressDetails),
          coordinates: position,
        );
      } else {
        throw Exception('Failed to reverse geocode');
      }
    } catch (e) {
      throw Exception('Error reverse geocoding: $e');
    }
  }

  /// Search for a specific address and return coordinates
  Future<SearchResult> searchAddress(String query) async {
    try {
      final url =
          '$_baseUrl/search?format=jsonv2&q=${Uri.encodeQueryComponent(query)}&addressdetails=1&limit=1';
      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data.isNotEmpty) {
          final result = data[0];
          final position = LatLng(
            double.parse(result['lat']),
            double.parse(result['lon']),
          );

          final addressData = await reverseGeocode(position);

          return SearchResult(position: position, addressData: addressData);
        } else {
          throw Exception('No results found for "$query"');
        }
      } else {
        throw Exception('Failed to search address');
      }
    } catch (e) {
      throw Exception('Error searching address: $e');
    }
  }

  /// Build street address from components
  String _buildStreetAddress(Map<String, dynamic> addressDetails) {
    String houseNumber = _extractAddressComponent(addressDetails, [
      'house_number',
    ]);
    final road = _extractAddressComponent(addressDetails, ['road', 'street']);

    // Remove apartment/unit info from house number if it exists
    if (houseNumber.isNotEmpty) {
      // Remove common apartment patterns to avoid duplication
      final patterns = [
        RegExp(
          r'\s*(?:apt|apartment|unit|suite|#)\s*[a-zA-Z0-9-]+$',
          caseSensitive: false,
        ),
        RegExp(r'-[a-zA-Z0-9]+$'), // Remove "-4A" style suffixes
        RegExp(r'\s*[a-zA-Z]$'), // Remove single letter suffixes like "123 A"
      ];

      for (final pattern in patterns) {
        houseNumber = houseNumber.replaceFirst(pattern, '').trim();
      }
    }

    if (houseNumber.isNotEmpty && road.isNotEmpty) {
      return '$houseNumber $road';
    } else if (road.isNotEmpty) {
      return road;
    }
    return '';
  }

  /// Extract address component with fallbacks
  String _extractAddressComponent(
    Map<String, dynamic> addressDetails,
    List<String> keys,
  ) {
    for (String key in keys) {
      final value = addressDetails[key]?.toString().trim();
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }
    return '';
  }

  /// Extract apartment/unit number from address details
  String _extractApartmentNumber(Map<String, dynamic> addressDetails) {
    // Try extracting from common apartment/unit fields
    String apartmentNumber = _extractAddressComponent(addressDetails, [
      'unit',
      'apartment',
      'flat',
      'suite',
      'apt',
    ]);

    // If not found, try to parse from house_number field
    if (apartmentNumber.isEmpty) {
      final houseNumber = addressDetails['house_number']?.toString() ?? '';
      if (houseNumber.isNotEmpty) {
        // Look for patterns like "123 Apt 4", "123-4", "123 Unit B", etc.
        final patterns = [
          RegExp(
            r'(?:apt|apartment|unit|suite|#)\s*([a-zA-Z0-9-]+)',
            caseSensitive: false,
          ),
          RegExp(r'(\d+)-([a-zA-Z0-9]+)$'), // e.g., "123-4A"
          RegExp(r'(\d+)\s*([a-zA-Z])$'), // e.g., "123 A"
        ];

        for (final pattern in patterns) {
          final match = pattern.firstMatch(houseNumber);
          if (match != null) {
            // For the second pattern, we want the second group (after the dash)
            // For others, we want the last group
            apartmentNumber =
                match.groupCount >= 2 && pattern == patterns[1]
                    ? match.group(2) ?? ''
                    : match.group(match.groupCount) ?? '';
            break;
          }
        }
      }
    }

    return apartmentNumber;
  }

  /// Convert meters to miles
  static double metersToMiles(double meters) {
    return meters / 1609.34;
  }

  /// Convert miles to meters
  static double milesToMeters(double miles) {
    return miles * 1609.34;
  }

  void dispose() {
    _searchDebounceTimer?.cancel();
  }
}

class AddressSuggestion {
  final String displayName;
  final LatLng coordinates;
  final Map<String, dynamic> addressDetails;

  AddressSuggestion({
    required this.displayName,
    required this.coordinates,
    required this.addressDetails,
  });

  factory AddressSuggestion.fromJson(Map<String, dynamic> json) {
    return AddressSuggestion(
      displayName: json['display_name'] ?? '',
      coordinates: LatLng(
        double.tryParse(json['lat'].toString()) ?? 0.0,
        double.tryParse(json['lon'].toString()) ?? 0.0,
      ),
      addressDetails: json['address'] ?? {},
    );
  }
}

class SearchResult {
  final LatLng position;
  final AddressFormData addressData;

  SearchResult({required this.position, required this.addressData});
}

class LocationException implements Exception {
  final String message;
  LocationException(this.message);

  @override
  String toString() => message;
}
