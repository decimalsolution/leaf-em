import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:leaf_em/models/address_form_data.dart';

class GeocodingService {
  static const String _baseUrl = 'https://maps.googleapis.com/maps/api/geocode';

  // Add your Google Maps API key here
  static const String _apiKey = 'AIzaSyDa_HZg-M-drYwfM8SRcs3tfYWPytSjSHI';

  final Dio _dio = Dio();
  Timer? _searchDebounceTimer;

  GeocodingService() {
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

  /// Search for address suggestions using Google Places API (Autocomplete)
  Future<List<AddressSuggestion>> searchAddressSuggestions(String query) async {
    if (query.isEmpty) return [];

    final completer = Completer<List<AddressSuggestion>>();

    // Cancel previous timer
    _searchDebounceTimer?.cancel();

    // Set new timer for debounced search
    _searchDebounceTimer = Timer(Duration(milliseconds: 500), () async {
      try {
        // Using Google Places Autocomplete API for suggestions
        final url =
            'https://maps.googleapis.com/maps/api/place/autocomplete/json'
            '?input=${Uri.encodeQueryComponent(query)}'
            '&components=country:us'
            '&types=address'
            '&key=$_apiKey';

        final response = await _dio.get(url);

        if (response.statusCode == 200) {
          final data = response.data;
          if (data['status'] == 'OK') {
            final predictions = data['predictions'] as List;
            final suggestions = <AddressSuggestion>[];

            // For each suggestion, get detailed coordinates using Place Details API
            for (final prediction in predictions.take(5)) {
              try {
                final placeId = prediction['place_id'];
                final detailsUrl =
                    'https://maps.googleapis.com/maps/api/place/details/json'
                    '?place_id=$placeId'
                    '&fields=geometry,address_components,formatted_address'
                    '&key=$_apiKey';

                final detailsResponse = await _dio.get(detailsUrl);

                if (detailsResponse.statusCode == 200 &&
                    detailsResponse.data['status'] == 'OK') {
                  final place = detailsResponse.data['result'];
                  final geometry = place['geometry'];
                  final location = geometry['location'];

                  suggestions.add(
                    AddressSuggestion(
                      displayName: prediction['description'] ?? '',
                      coordinates: LatLng(
                        location['lat'].toDouble(),
                        location['lng'].toDouble(),
                      ),
                      addressDetails: _parseAddressComponents(
                        place['address_components'] ?? [],
                      ),
                      placeId: placeId,
                    ),
                  );
                }
              } catch (e) {
                // Skip this suggestion if there's an error
                continue;
              }
            }

            completer.complete(suggestions);
          } else {
            completer.completeError('Google API error: ${data['status']}');
          }
        } else {
          completer.completeError('Failed to search suggestions');
        }
      } catch (e) {
        completer.completeError('Error searching suggestions: $e');
      }
    });

    return completer.future;
  }

  /// Reverse geocode coordinates to address using Google Geocoding API
  Future<AddressFormData> reverseGeocode(LatLng position) async {
    try {
      final url =
          '$_baseUrl/json'
          '?latlng=${position.latitude},${position.longitude}'
          '&result_type=street_address|premise'
          '&key=$_apiKey';

      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'OK' && data['results'].isNotEmpty) {
          final result = data['results'][0];
          final addressComponents = result['address_components'] as List;
          final parsedComponents = _parseAddressComponents(addressComponents);

          return AddressFormData(
            fullAddress: result['formatted_address'] ?? 'Unknown address',
            street1: _buildStreetAddress(parsedComponents),
            street2:
                '', // Google doesn't typically return street2 in components
            city:
                parsedComponents['locality'] ??
                parsedComponents['sublocality'] ??
                '',
            state: parsedComponents['administrative_area_level_1'] ?? '',
            zipCode: parsedComponents['postal_code'] ?? '',
            apartmentNumber: _extractApartmentNumber(
              result['formatted_address'] ?? '',
            ),
            coordinates: position,
          );
        } else {
          throw Exception('No results found for coordinates');
        }
      } else {
        throw Exception('Failed to reverse geocode');
      }
    } catch (e) {
      throw Exception('Error reverse geocoding: $e');
    }
  }

  /// Search for a specific address and return coordinates using Google Geocoding API
  Future<SearchResult> searchAddress(String query) async {
    try {
      final url =
          '$_baseUrl/json'
          '?address=${Uri.encodeQueryComponent(query)}'
          '&components=country:US'
          '&key=$_apiKey';

      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'OK' && data['results'].isNotEmpty) {
          final result = data['results'][0];
          final geometry = result['geometry'];
          final location = geometry['location'];

          final position = LatLng(
            location['lat'].toDouble(),
            location['lng'].toDouble(),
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

  /// Parse Google's address components format
  Map<String, String> _parseAddressComponents(List addressComponents) {
    final Map<String, String> components = {};

    for (final component in addressComponents) {
      final types = component['types'] as List;
      final value = component['long_name'] ?? component['short_name'] ?? '';

      for (final type in types) {
        components[type.toString()] = value.toString();
      }
    }

    return components;
  }

  /// Build street address from Google's address components
  String _buildStreetAddress(Map<String, String> components) {
    final streetNumber = components['street_number'] ?? '';
    final route = components['route'] ?? '';

    if (streetNumber.isNotEmpty && route.isNotEmpty) {
      return '$streetNumber $route';
    } else if (route.isNotEmpty) {
      return route;
    }
    return '';
  }

  /// Extract apartment/unit number from formatted address
  String _extractApartmentNumber(String formattedAddress) {
    // Look for patterns like "Apt 4", "Unit B", "#123", etc.
    final patterns = [
      RegExp(
        r'(?:apt|apartment|unit|suite|#)\s*([a-zA-Z0-9-]+)',
        caseSensitive: false,
      ),
      RegExp(r'(\d+)-([a-zA-Z0-9]+)$'), // e.g., "123-4A"
      RegExp(r',\s*([a-zA-Z0-9-]+)$'), // e.g., "123 Main St, 4A"
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(formattedAddress);
      if (match != null) {
        // For the second pattern, we want the second group (after the dash)
        // For others, we want the last group
        return match.groupCount >= 2 && pattern == patterns[1]
            ? match.group(2) ?? ''
            : match.group(match.groupCount) ?? '';
      }
    }

    return '';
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
  final Map<String, String> addressDetails;
  final String? placeId;

  AddressSuggestion({
    required this.displayName,
    required this.coordinates,
    required this.addressDetails,
    this.placeId,
  });

  factory AddressSuggestion.fromJson(Map<String, dynamic> json) {
    return AddressSuggestion(
      displayName: json['description'] ?? '',
      coordinates: LatLng(
        double.tryParse(json['geometry']['location']['lat'].toString()) ?? 0.0,
        double.tryParse(json['geometry']['location']['lng'].toString()) ?? 0.0,
      ),
      addressDetails: json['address_details'] ?? {},
      placeId: json['place_id'],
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
