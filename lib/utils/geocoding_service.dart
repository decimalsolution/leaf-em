import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:leaf_em/models/address_form_data.dart';

class GeocodingService {
  static const String _baseUrl = 'https://maps.googleapis.com/maps/api/geocode';
  static const String _placesUrl = 'https://maps.googleapis.com/maps/api/place';

  // Add your Google Maps API key here
  static const String _apiKey = 'AIzaSyDa_HZg-M-drYwfM8SRcs3tfYWPytSjSHI';

  final Dio _dio = Dio();
  Timer? _searchDebounceTimer;

  GeocodingService() {
    _dio.options.headers['Accept'] = 'application/json';
    _dio.options.connectTimeout = Duration(seconds: 10);
    _dio.options.receiveTimeout = Duration(seconds: 10);
  }

  /// Get current location with enhanced permission handling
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
        timeLimit: const Duration(seconds: 15),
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

  /// Enhanced address suggestions with better filtering and details
  Future<List<AddressSuggestion>> searchAddressSuggestions(String query) async {
    if (query.trim().isEmpty || query.trim().length < 2) return [];

    final completer = Completer<List<AddressSuggestion>>();

    // Cancel previous timer
    _searchDebounceTimer?.cancel();

    // Set new timer for debounced search
    _searchDebounceTimer = Timer(Duration(milliseconds: 300), () async {
      try {
        // Enhanced autocomplete with better filtering
        final url =
            '$_placesUrl/autocomplete/json'
            '?input=${Uri.encodeQueryComponent(query.trim())}'
            '&components=country:us'
            '&types=address|establishment|geocode'
            '&language=en'
            '&key=$_apiKey';

        final response = await _dio.get(url);

        if (response.statusCode == 200) {
          final data = response.data;
          if (data['status'] == 'OK') {
            final predictions = data['predictions'] as List;
            final suggestions = <AddressSuggestion>[];

            // Process suggestions with enhanced details
            for (final prediction in predictions.take(6)) {
              try {
                final suggestion = await _buildDetailedSuggestion(prediction);
                if (suggestion != null) {
                  suggestions.add(suggestion);
                }
              } catch (e) {
                // Skip this suggestion if there's an error
                print('Error building suggestion: $e');
                continue;
              }
            }

            // Sort suggestions by relevance and address type
            suggestions.sort((a, b) => _rankSuggestion(a, b, query));

            completer.complete(suggestions);
          } else {
            final errorMessage = data['error_message'] ?? data['status'];
            completer.completeError('Google API error: $errorMessage');
          }
        } else {
          completer.completeError('Network error: ${response.statusCode}');
        }
      } catch (e) {
        completer.completeError('Error searching suggestions: $e');
      }
    });

    return completer.future;
  }

  /// Build detailed suggestion with enhanced address parsing
  Future<AddressSuggestion?> _buildDetailedSuggestion(
    Map<String, dynamic> prediction,
  ) async {
    final placeId = prediction['place_id'];
    if (placeId == null) return null;

    final detailsUrl =
        '$_placesUrl/details/json'
        '?place_id=$placeId'
        '&fields=geometry,address_components,formatted_address,types,name'
        '&key=$_apiKey';

    final detailsResponse = await _dio.get(detailsUrl);

    if (detailsResponse.statusCode == 200 &&
        detailsResponse.data['status'] == 'OK') {
      final place = detailsResponse.data['result'];
      final geometry = place['geometry'];
      final location = geometry['location'];

      final addressComponents = place['address_components'] as List? ?? [];
      final parsedComponents = _parseAddressComponentsEnhanced(
        addressComponents,
      );

      return AddressSuggestion(
        displayName: prediction['description'] ?? '',
        coordinates: LatLng(
          location['lat'].toDouble(),
          location['lng'].toDouble(),
        ),
        addressDetails: parsedComponents,
        placeId: placeId,
        suggestionType: _determineSuggestionType(
          place['types'] as List? ?? [],
          parsedComponents,
        ),
        structuredFormatting: prediction['structured_formatting'],
      );
    }

    return null;
  }

  /// Enhanced reverse geocoding with multiple result types
  Future<AddressFormData> reverseGeocode(LatLng position) async {
    try {
      final url =
          '$_baseUrl/json'
          '?latlng=${position.latitude},${position.longitude}'
          '&result_type=street_address|premise|subpremise|neighborhood'
          '&language=en'
          '&key=$_apiKey';

      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'OK' && data['results'].isNotEmpty) {
          final results = data['results'] as List;

          // Find the best result based on type hierarchy
          final bestResult = _selectBestReverseGeocodeResult(results);

          if (bestResult != null) {
            final addressComponents = bestResult['address_components'] as List;
            final parsedComponents = _parseAddressComponentsEnhanced(
              addressComponents,
            );

            return _buildRobustAddressFormData(
              bestResult,
              parsedComponents,
              position,
            );
          }
        }

        throw Exception('No valid address found for coordinates');
      } else {
        throw Exception('Geocoding API error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error reverse geocoding: $e');
    }
  }

  /// Enhanced address search with multiple result handling
  Future<SearchResult> searchAddress(String query) async {
    try {
      final cleanQuery = query.trim();
      if (cleanQuery.isEmpty) {
        throw Exception('Search query cannot be empty');
      }

      final url =
          '$_baseUrl/json'
          '?address=${Uri.encodeQueryComponent(cleanQuery)}'
          '&components=country:US'
          '&language=en'
          '&key=$_apiKey';

      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'OK' && data['results'].isNotEmpty) {
          final results = data['results'] as List;
          final bestResult = _selectBestGeocodeResult(results, cleanQuery);

          if (bestResult != null) {
            final geometry = bestResult['geometry'];
            final location = geometry['location'];

            final position = LatLng(
              location['lat'].toDouble(),
              location['lng'].toDouble(),
            );

            final addressComponents = bestResult['address_components'] as List;
            final parsedComponents = _parseAddressComponentsEnhanced(
              addressComponents,
            );

            final addressData = _buildRobustAddressFormData(
              bestResult,
              parsedComponents,
              position,
            );

            return SearchResult(position: position, addressData: addressData);
          }
        }

        final status = data['status'];
        final errorMessage = data['error_message'] ?? 'No results found';
        throw Exception('Geocoding failed: $status - $errorMessage');
      } else {
        throw Exception('Network error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error searching address: $e');
    }
  }

  /// Enhanced address component parsing with comprehensive type mapping
  Map<String, String> _parseAddressComponentsEnhanced(List addressComponents) {
    final Map<String, String> components = {};
    final Map<String, String> shortComponents = {};

    for (final component in addressComponents) {
      final types = component['types'] as List;
      final longName = component['long_name']?.toString() ?? '';
      final shortName = component['short_name']?.toString() ?? '';

      for (final type in types) {
        final typeStr = type.toString();
        components[typeStr] = longName;
        shortComponents[typeStr] = shortName;
      }
    }

    // Add short name variants for commonly used components
    if (shortComponents['administrative_area_level_1']?.isNotEmpty == true) {
      components['state_short'] =
          shortComponents['administrative_area_level_1']!;
    }
    if (shortComponents['country']?.isNotEmpty == true) {
      components['country_short'] = shortComponents['country']!;
    }

    return components;
  }

  /// Build comprehensive AddressFormData with fallbacks
  AddressFormData _buildRobustAddressFormData(
    Map<String, dynamic> result,
    Map<String, String> components,
    LatLng position,
  ) {
    final formattedAddress = result['formatted_address']?.toString() ?? '';

    return AddressFormData(
      fullAddress: formattedAddress,
      street1: _buildEnhancedStreetAddress(components, formattedAddress),
      street2: _extractSecondaryAddress(components, formattedAddress),
      city: _extractCity(components),
      state: _extractState(components),
      zipCode: _extractZipCode(components),
      apartmentNumber: _extractApartmentNumberEnhanced(
        formattedAddress,
        components,
      ),
      coordinates: position,
      // neighborhood: _extractNeighborhood(components),
      // county: _extractCounty(components),
      country: _extractCountry(components),
    );
  }

  /// Enhanced street address building with multiple fallbacks
  String _buildEnhancedStreetAddress(
    Map<String, String> components,
    String formattedAddress,
  ) {
    // Primary method: street_number + route
    final streetNumber = components['street_number'] ?? '';
    final route = components['route'] ?? '';

    if (streetNumber.isNotEmpty && route.isNotEmpty) {
      return '$streetNumber $route'.trim();
    }

    // Fallback 1: Just route name
    if (route.isNotEmpty) {
      return route;
    }

    // Fallback 2: Try premise or subpremise
    final premise = components['premise'] ?? '';
    if (premise.isNotEmpty) {
      return premise;
    }

    // Fallback 3: Extract from formatted address
    return _extractStreetFromFormatted(formattedAddress);
  }

  /// Extract street address from formatted address string
  String _extractStreetFromFormatted(String formattedAddress) {
    final parts = formattedAddress.split(',');
    if (parts.isNotEmpty) {
      // First part is usually the street address
      String streetPart = parts[0].trim();

      // Remove apartment/unit info if present
      streetPart = streetPart.replaceAll(
        RegExp(
          r'\s*(?:apt|apartment|unit|suite|#)\s*[a-zA-Z0-9-]+',
          caseSensitive: false,
        ),
        '',
      );

      return streetPart.trim();
    }
    return '';
  }

  /// Extract secondary address (apartment, suite, etc.)
  String _extractSecondaryAddress(
    Map<String, String> components,
    String formattedAddress,
  ) {
    // Check subpremise first
    final subpremise = components['subpremise'] ?? '';

    print("subpremise $subpremise");
    if (subpremise.isNotEmpty) {
      return subpremise;
    }

    // Extract from formatted address
    return _extractApartmentNumberEnhanced(formattedAddress, components);
  }

  /// Robust city extraction with multiple fallbacks
  String _extractCity(Map<String, String> components) {
    // Priority order for city determination
    final cityTypes = [
      'locality',
      'sublocality_level_1',
      'sublocality',
      'administrative_area_level_3',
      'administrative_area_level_2',
    ];

    for (final type in cityTypes) {
      final value = components[type];
      if (value?.isNotEmpty == true) {
        return value!;
      }
    }

    return '';
  }

  /// Extract state with short and long name support
  String _extractState(Map<String, String> components) {
    return components['administrative_area_level_1'] ??
        components['state_short'] ??
        '';
  }

  /// Enhanced ZIP code extraction
  String _extractZipCode(Map<String, String> components) {
    final zipCode = components['postal_code'] ?? '';
    final zipCodeSuffix = components['postal_code_suffix'] ?? '';

    if (zipCode.isNotEmpty && zipCodeSuffix.isNotEmpty) {
      return '$zipCode-$zipCodeSuffix';
    }

    return zipCode;
  }

  /// Extract neighborhood information
  String _extractNeighborhood(Map<String, String> components) {
    final neighborhoodTypes = [
      'neighborhood',
      'sublocality_level_2',
      'sublocality_level_3',
    ];

    for (final type in neighborhoodTypes) {
      final value = components[type];
      if (value?.isNotEmpty == true) {
        return value!;
      }
    }

    return '';
  }

  /// Extract county information
  String _extractCounty(Map<String, String> components) {
    return components['administrative_area_level_2'] ?? '';
  }

  /// Extract country information
  String _extractCountry(Map<String, String> components) {
    return components['country'] ?? components['country_short'] ?? '';
  }

  /// Enhanced apartment number extraction with multiple patterns
  String _extractApartmentNumberEnhanced(
    String formattedAddress,
    Map<String, String> components,
  ) {
    // First check subpremise component
    final subpremise = components['subpremise'];
    if (subpremise?.isNotEmpty == true) {
      return subpremise!;
    }

    // Enhanced regex patterns for apartment detection
    // final patterns = [
    //   // Standard apartment formats
    //   RegExp(
    //     r'(?:apt|apartment|unit|suite|ste|#)\s*([a-zA-Z0-9-]+)',
    //     caseSensitive: false,
    //   ),
    //   // Building-unit formats like "123-4A"
    //   RegExp(r'(\d+)-([a-zA-Z0-9]+)$'),
    //   // Comma-separated unit like "123 Main St, 4A"
    //   RegExp(r',\s*([a-zA-Z0-9-]+)$'),
    //   // Floor formats like "Floor 2", "2nd Floor"
    //   RegExp(r'(?:floor|fl)\s*([a-zA-Z0-9-]+)', caseSensitive: false),
    //   RegExp(r'(\d+)(?:st|nd|rd|th)\s*floor', caseSensitive: false),
    //   // Building formats
    //   RegExp(r'(?:building|bldg)\s*([a-zA-Z0-9-]+)', caseSensitive: false),
    //   // Room formats
    //   RegExp(r'(?:room|rm)\s*([a-zA-Z0-9-]+)', caseSensitive: false),

    final patterns = [
      // Standard apartment formats with explicit keywords
      RegExp(
        r'(?:apt|apartment|unit|suite|ste)\s*\.?\s*([a-zA-Z0-9-]+)(?:\s|$)',
        caseSensitive: false,
      ),
      // Hash symbol followed by unit
      RegExp(r'#\s*([a-zA-Z0-9-]+)(?:\s|$)'),
      // Building-unit formats like "123-4A" (only if contains letters)
      RegExp(r'(\d+)-([a-zA-Z]+\d*|\d*[a-zA-Z]+)'),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(formattedAddress);
      if (match != null) {
        String? extracted;

        if (pattern == patterns[1]) {
          // For building-unit format, return the unit part
          extracted = match.group(2);
        } else if (pattern == patterns[4]) {
          // For ordinal floor format, return the floor number
          extracted = match.group(1);
        } else {
          // For most patterns, return the last captured group
          extracted = match.group(match.groupCount);
        }

        if (extracted?.isNotEmpty == true) {
          return extracted!.trim();
        }
      }
    }

    return '';
  }

  /// Select the best reverse geocode result based on type priority
  Map<String, dynamic>? _selectBestReverseGeocodeResult(List results) {
    // Priority order for result types
    final typePriority = [
      'street_address',
      'premise',
      'subpremise',
      'route',
      'intersection',
      'neighborhood',
      'locality',
    ];

    for (final priority in typePriority) {
      for (final result in results) {
        final types = result['types'] as List? ?? [];
        if (types.contains(priority)) {
          return result;
        }
      }
    }

    // If no priority match, return first result
    return results.isNotEmpty ? results[0] : null;
  }

  /// Select the best geocode result for forward geocoding
  Map<String, dynamic>? _selectBestGeocodeResult(List results, String query) {
    if (results.isEmpty) return null;

    // Score each result
    Map<Map<String, dynamic>, double> scores = {};

    for (final result in results) {
      double score = 0.0;
      final types = result['types'] as List? ?? [];
      final formattedAddress = result['formatted_address']?.toString() ?? '';

      // Type-based scoring
      if (types.contains('street_address')) score += 10;
      if (types.contains('premise')) score += 8;
      if (types.contains('subpremise')) score += 6;
      if (types.contains('route')) score += 4;
      if (types.contains('locality')) score += 2;

      // Partial match bonus
      if (formattedAddress.toLowerCase().contains(query.toLowerCase())) {
        score += 5;
      }

      scores[result] = score;
    }

    // Return highest scoring result
    final sortedResults =
        scores.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return sortedResults.isNotEmpty ? sortedResults.first.key : results[0];
  }

  /// Determine suggestion type for better categorization
  AddressSuggestionType _determineSuggestionType(
    List types,
    Map<String, String> components,
  ) {
    if (types.contains('street_address') || types.contains('premise')) {
      return AddressSuggestionType.streetAddress;
    }
    if (types.contains('establishment')) {
      return AddressSuggestionType.business;
    }
    if (types.contains('locality') ||
        types.contains('administrative_area_level_3')) {
      return AddressSuggestionType.city;
    }
    if (types.contains('administrative_area_level_1')) {
      return AddressSuggestionType.state;
    }
    if (types.contains('postal_code')) {
      return AddressSuggestionType.zipCode;
    }
    if (types.contains('neighborhood') || types.contains('sublocality')) {
      return AddressSuggestionType.neighborhood;
    }

    return AddressSuggestionType.general;
  }

  /// Rank suggestions for better ordering
  int _rankSuggestion(AddressSuggestion a, AddressSuggestion b, String query) {
    final queryLower = query.toLowerCase();

    // Prioritize exact matches
    final aExact = a.displayName.toLowerCase().startsWith(queryLower);
    final bExact = b.displayName.toLowerCase().startsWith(queryLower);

    if (aExact && !bExact) return -1;
    if (!aExact && bExact) return 1;

    // Prioritize by suggestion type
    final typeOrder = {
      AddressSuggestionType.streetAddress: 0,
      AddressSuggestionType.business: 1,
      AddressSuggestionType.neighborhood: 2,
      AddressSuggestionType.city: 3,
      AddressSuggestionType.zipCode: 4,
      AddressSuggestionType.state: 5,
      AddressSuggestionType.general: 6,
    };

    final aTypeRank = typeOrder[a.suggestionType] ?? 6;
    final bTypeRank = typeOrder[b.suggestionType] ?? 6;

    if (aTypeRank != bTypeRank) {
      return aTypeRank.compareTo(bTypeRank);
    }

    // Finally, sort alphabetically
    return a.displayName.compareTo(b.displayName);
  }

  /// Validate coordinates are within reasonable bounds
  bool _isValidCoordinate(LatLng position) {
    return position.latitude >= -90 &&
        position.latitude <= 90 &&
        position.longitude >= -180 &&
        position.longitude <= 180;
  }

  /// Convert meters to miles
  static double metersToMiles(double meters) {
    return meters / 1609.34;
  }

  /// Convert miles to meters
  static double milesToMeters(double miles) {
    return miles * 1609.34;
  }

  /// Calculate distance between two points
  static double calculateDistance(LatLng point1, LatLng point2) {
    return Geolocator.distanceBetween(
      point1.latitude,
      point1.longitude,
      point2.latitude,
      point2.longitude,
    );
  }

  /// Check if API key is configured
  static bool get isApiKeyConfigured =>
      _apiKey.isNotEmpty && _apiKey != 'YOUR_API_KEY_HERE';

  void dispose() {
    _searchDebounceTimer?.cancel();
  }
}

/// Enhanced AddressSuggestion class with additional metadata
class AddressSuggestion {
  final String displayName;
  final LatLng coordinates;
  final Map<String, String> addressDetails;
  final String? placeId;
  final AddressSuggestionType suggestionType;
  final Map<String, dynamic>? structuredFormatting;

  AddressSuggestion({
    required this.displayName,
    required this.coordinates,
    required this.addressDetails,
    this.placeId,
    this.suggestionType = AddressSuggestionType.general,
    this.structuredFormatting,
  });

  /// Get formatted street address
  String get streetAddress {
    final streetNumber = addressDetails['street_number'] ?? '';
    final route = addressDetails['route'] ?? '';

    if (streetNumber.isNotEmpty && route.isNotEmpty) {
      return '$streetNumber $route';
    }
    return route;
  }

  /// Get city name
  String get city {
    return addressDetails['locality'] ??
        addressDetails['sublocality_level_1'] ??
        addressDetails['sublocality'] ??
        '';
  }

  /// Get state name
  String get state {
    return addressDetails['administrative_area_level_1'] ?? '';
  }

  /// Get ZIP code
  String get zipCode {
    final zip = addressDetails['postal_code'] ?? '';
    final zipSuffix = addressDetails['postal_code_suffix'] ?? '';

    if (zip.isNotEmpty && zipSuffix.isNotEmpty) {
      return '$zip-$zipSuffix';
    }
    return zip;
  }

  factory AddressSuggestion.fromJson(Map<String, dynamic> json) {
    return AddressSuggestion(
      displayName: json['description'] ?? '',
      coordinates: LatLng(
        double.tryParse(json['geometry']['location']['lat'].toString()) ?? 0.0,
        double.tryParse(json['geometry']['location']['lng'].toString()) ?? 0.0,
      ),
      addressDetails: Map<String, String>.from(json['address_details'] ?? {}),
      placeId: json['place_id'],
      suggestionType: AddressSuggestionType.values.firstWhere(
        (type) => type.toString() == json['suggestion_type'],
        orElse: () => AddressSuggestionType.general,
      ),
      structuredFormatting: json['structured_formatting'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'description': displayName,
      'geometry': {
        'location': {'lat': coordinates.latitude, 'lng': coordinates.longitude},
      },
      'address_details': addressDetails,
      'place_id': placeId,
      'suggestion_type': suggestionType.toString(),
      'structured_formatting': structuredFormatting,
    };
  }
}

/// Enhanced SearchResult with validation
class SearchResult {
  final LatLng position;
  final AddressFormData addressData;

  SearchResult({required this.position, required this.addressData});

  /// Validate the search result
  bool get isValid {
    return position.latitude >= -90 &&
        position.latitude <= 90 &&
        position.longitude >= -180 &&
        position.longitude <= 180 &&
        addressData.fullAddress != null &&
        addressData.fullAddress!.isNotEmpty;
  }
}

/// Address suggestion types for better categorization
enum AddressSuggestionType {
  streetAddress,
  business,
  neighborhood,
  city,
  state,
  zipCode,
  general,
}

/// Enhanced LocationException with error codes
class LocationException implements Exception {
  final String message;
  final LocationErrorCode? errorCode;

  LocationException(this.message, [this.errorCode]);

  @override
  String toString() => message;
}

/// Location error codes for better error handling
enum LocationErrorCode {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  networkError,
  apiError,
  unknown,
}
