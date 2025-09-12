import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:leaf_em/models/address_form_data.dart';

class GeocodingService {
  static const String _baseUrl = 'https://maps.googleapis.com/maps/api/geocode';
  static const String _apiKey = 'AIzaSyDa_HZg-M-drYwfM8SRcs3tfYWPytSjSHI';

  final Dio _dio = Dio();
  Timer? _searchDebounceTimer;

  // State abbreviation to full name mapping
  static const Map<String, String> _stateAbbreviations = {
    'AL': 'Alabama', 'AK': 'Alaska', 'AZ': 'Arizona', 'AR': 'Arkansas',
    'CA': 'California', 'CO': 'Colorado', 'CT': 'Connecticut', 'DE': 'Delaware',
    'FL': 'Florida', 'GA': 'Georgia', 'HI': 'Hawaii', 'ID': 'Idaho',
    'IL': 'Illinois', 'IN': 'Indiana', 'IA': 'Iowa', 'KS': 'Kansas',
    'KY': 'Kentucky', 'LA': 'Louisiana', 'ME': 'Maine', 'MD': 'Maryland',
    'MA': 'Massachusetts',
    'MI': 'Michigan',
    'MN': 'Minnesota',
    'MS': 'Mississippi',
    'MO': 'Missouri', 'MT': 'Montana', 'NE': 'Nebraska', 'NV': 'Nevada',
    'NH': 'New Hampshire',
    'NJ': 'New Jersey',
    'NM': 'New Mexico',
    'NY': 'New York',
    'NC': 'North Carolina',
    'ND': 'North Dakota',
    'OH': 'Ohio',
    'OK': 'Oklahoma',
    'OR': 'Oregon',
    'PA': 'Pennsylvania',
    'RI': 'Rhode Island',
    'SC': 'South Carolina',
    'SD': 'South Dakota', 'TN': 'Tennessee', 'TX': 'Texas', 'UT': 'Utah',
    'VT': 'Vermont',
    'VA': 'Virginia',
    'WA': 'Washington',
    'WV': 'West Virginia',
    'WI': 'Wisconsin', 'WY': 'Wyoming',
    // Territories and DC
    'DC': 'District of Columbia', 'PR': 'Puerto Rico', 'VI': 'Virgin Islands',
    'AS': 'American Samoa', 'GU': 'Guam', 'MP': 'Northern Mariana Islands',
  };

  GeocodingService() {
    _dio.options.headers['Accept'] = 'application/json';
    _dio.options.connectTimeout = Duration(seconds: 10);
    _dio.options.receiveTimeout = Duration(seconds: 10);
  }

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
      if (e is LocationException) rethrow;
      throw LocationException(
        'Failed to get current location: ${e.toString()}',
      );
    }
  }

  Future<List<AddressSuggestion>> searchAddressSuggestions(String query) async {
    if (query.trim().isEmpty) return [];

    final completer = Completer<List<AddressSuggestion>>();
    _searchDebounceTimer?.cancel();

    _searchDebounceTimer = Timer(Duration(milliseconds: 300), () async {
      try {
        final url =
            'https://maps.googleapis.com/maps/api/place/autocomplete/json'
            '?input=${Uri.encodeQueryComponent(query.trim())}'
            '&components=country:us'
            '&types=address'
            '&key=$_apiKey';

        final response = await _dio.get(url);

        if (response.statusCode == 200) {
          final data = response.data;
          if (data['status'] == 'OK') {
            final predictions = data['predictions'] as List;
            final suggestions = <AddressSuggestion>[];

            // Process suggestions in parallel for better performance
            final futures = predictions.take(5).map((prediction) async {
              try {
                final placeId = prediction['place_id'];
                final detailsUrl =
                    'https://maps.googleapis.com/maps/api/place/details/json'
                    '?place_id=$placeId'
                    '&fields=geometry,address_components,formatted_address,name'
                    '&key=$_apiKey';

                final detailsResponse = await _dio.get(detailsUrl);

                if (detailsResponse.statusCode == 200 &&
                    detailsResponse.data['status'] == 'OK') {
                  final place = detailsResponse.data['result'];
                  final geometry = place['geometry'];
                  final location = geometry['location'];

                  return AddressSuggestion(
                    displayName: prediction['description'] ?? '',
                    coordinates: LatLng(
                      location['lat'].toDouble(),
                      location['lng'].toDouble(),
                    ),
                    addressDetails: _parseAddressComponentsRobust(
                      place['address_components'] ?? [],
                    ),
                    placeId: placeId,
                    formattedAddress: place['formatted_address'] ?? '',
                  );
                }
              } catch (e) {
                // Log error but don't break the flow
                print('Error processing suggestion: $e');
              }
              return null;
            });

            final results = await Future.wait(futures);
            suggestions.addAll(
              results.where((s) => s != null).cast<AddressSuggestion>(),
            );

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

  Future<AddressFormData> reverseGeocode(LatLng position) async {
    try {
      final url =
          '$_baseUrl/json'
          '?latlng=${position.latitude},${position.longitude}'
          '&result_type=street_address|premise|subpremise|establishment'
          '&key=$_apiKey';

      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'OK' && data['results'].isNotEmpty) {
          // Try multiple results for better accuracy
          for (final result in data['results']) {
            final addressComponents = result['address_components'] as List;
            final parsedComponents = _parseAddressComponentsRobust(
              addressComponents,
            );

            // Skip if we don't have essential components
            if (!_hasEssentialComponents(parsedComponents)) continue;

            final addressData = _buildRobustAddressData(
              result,
              parsedComponents,
              position,
            );

            if (addressData != null) return addressData;
          }

          // Fallback to first result if no good match found
          final result = data['results'][0];
          final addressComponents = result['address_components'] as List;
          final parsedComponents = _parseAddressComponentsRobust(
            addressComponents,
          );

          return _buildRobustAddressData(result, parsedComponents, position) ??
              _buildFallbackAddressData(result, position);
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

  Future<SearchResult> searchAddress(String query) async {
    try {
      final url =
          '$_baseUrl/json'
          '?address=${Uri.encodeQueryComponent(query.trim())}'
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

  /// Robust address component parsing with fallbacks and validation
  Map<String, String> _parseAddressComponentsRobust(List addressComponents) {
    final Map<String, String> components = {};
    final Map<String, List<String>> typeHierarchy = {
      'street_number': ['street_number'],
      'route': ['route'],
      'subpremise': ['subpremise'],
      'premise': ['premise'],
      'neighborhood': ['neighborhood', 'sublocality_level_1', 'sublocality'],
      'locality': ['locality', 'administrative_area_level_3'],
      'administrative_area_level_2': ['administrative_area_level_2'],
      'administrative_area_level_1': ['administrative_area_level_1'],
      'postal_code': ['postal_code'],
      'postal_code_suffix': ['postal_code_suffix'],
      'country': ['country'],
    };

    // First pass: collect all components
    final Map<String, Map<String, String>> allComponents = {};
    for (final component in addressComponents) {
      final types = List<String>.from(component['types'] ?? []);
      final longName = component['long_name']?.toString() ?? '';
      final shortName = component['short_name']?.toString() ?? '';

      for (final type in types) {
        allComponents[type] = {'long_name': longName, 'short_name': shortName};
      }
    }

    // Second pass: apply hierarchy and preferences
    for (final entry in typeHierarchy.entries) {
      final targetType = entry.key;
      final candidateTypes = entry.value;

      for (final candidateType in candidateTypes) {
        if (allComponents.containsKey(candidateType)) {
          final component = allComponents[candidateType]!;

          // Special handling for state - prefer long name, but convert short to long if needed
          if (targetType == 'administrative_area_level_1') {
            String stateValue = component['long_name']!;

            // If long_name is empty or looks like abbreviation, try short_name
            if (stateValue.isEmpty || stateValue.length == 2) {
              final shortName = component['short_name']!;
              stateValue = _getFullStateName(
                shortName.isNotEmpty ? shortName : stateValue,
              );
            } else {
              // Validate that long_name is actually a full state name
              stateValue = _validateAndConvertStateName(stateValue);
            }

            if (stateValue.isNotEmpty) {
              components[targetType] = stateValue;
              break;
            }
          } else {
            // For non-state fields, use existing logic
            final value = component['long_name']!;
            if (value.isNotEmpty) {
              components[targetType] = value;
              break;
            }
          }
        }
      }
    }

    return components;
  }

  /// Convert state abbreviation to full name, or return as-is if already full
  String _getFullStateName(String state) {
    if (state.isEmpty) return '';

    final upperState = state.toUpperCase();

    // If it's a 2-letter abbreviation, convert it
    if (upperState.length == 2 && _stateAbbreviations.containsKey(upperState)) {
      return _stateAbbreviations[upperState]!;
    }

    // If it's already a full name, return it
    if (_stateAbbreviations.containsValue(state)) {
      return state;
    }

    // Try case-insensitive match for full names
    for (final fullName in _stateAbbreviations.values) {
      if (fullName.toLowerCase() == state.toLowerCase()) {
        return fullName;
      }
    }

    // If no match found, return original (might be a territory or special case)
    return state;
  }

  /// Validate and convert state name to ensure it's in full format
  String _validateAndConvertStateName(String stateName) {
    if (stateName.isEmpty) return '';

    // If it's exactly 2 characters, treat as abbreviation
    if (stateName.length == 2) {
      return _getFullStateName(stateName);
    }

    // Check if it's already a valid full state name
    if (_stateAbbreviations.containsValue(stateName)) {
      return stateName;
    }

    // Try case-insensitive match
    for (final fullName in _stateAbbreviations.values) {
      if (fullName.toLowerCase() == stateName.toLowerCase()) {
        return fullName;
      }
    }

    // Check if it might be an abbreviation that got returned as long_name
    final upperState = stateName.toUpperCase();
    if (_stateAbbreviations.containsKey(upperState)) {
      return _stateAbbreviations[upperState]!;
    }

    // Return as-is if no conversion possible
    return stateName;
  }

  /// Check if address has essential components for a valid address
  bool _hasEssentialComponents(Map<String, String> components) {
    // Must have at least a route or premise, and either city or postal code
    final hasStreet =
        components.containsKey('route') ||
        components.containsKey('premise') ||
        components.containsKey('street_number');

    final hasLocation =
        components.containsKey('locality') ||
        components.containsKey('postal_code') ||
        components.containsKey('administrative_area_level_2');

    return hasStreet && hasLocation;
  }

  /// Build robust address data with multiple fallback strategies
  AddressFormData? _buildRobustAddressData(
    Map<String, dynamic> result,
    Map<String, String> components,
    LatLng position,
  ) {
    try {
      final formattedAddress = result['formatted_address']?.toString() ?? '';

      // Build street address with multiple strategies
      final street1 = _buildRobustStreetAddress(components, formattedAddress);

      // Extract apartment/unit info
      final apartmentInfo = _extractApartmentInfoRobust(
        components,
        formattedAddress,
      );

      // Get city with fallbacks
      final city = _getCityWithFallbacks(components);

      // Get state (now guaranteed to be full name)
      final state = components['administrative_area_level_1'] ?? '';

      // Get ZIP with suffix if available
      final zipCode = _buildZipCode(components);

      // Validate we have minimum required info
      if (street1.isEmpty && city.isEmpty && zipCode.isEmpty) {
        return null;
      }

      return AddressFormData(
        fullAddress: formattedAddress,
        street1: street1,
        street2: apartmentInfo['street2'] ?? '',
        city: city,
        state: state,
        zipCode: zipCode,
        apartmentNumber: apartmentInfo['apartment'] ?? '',
        coordinates: position,
      );
    } catch (e) {
      print('Error building address data: $e');
      return null;
    }
  }

  /// Build street address with multiple strategies and fallbacks
  String _buildRobustStreetAddress(
    Map<String, String> components,
    String formattedAddress,
  ) {
    // Strategy 1: Standard street_number + route
    final streetNumber = components['street_number'] ?? '';
    final route = components['route'] ?? '';

    if (streetNumber.isNotEmpty && route.isNotEmpty) {
      return '$streetNumber $route'.trim();
    }

    // Strategy 2: Just route
    if (route.isNotEmpty) {
      return route;
    }

    // Strategy 3: Premise (for buildings/complexes)
    final premise = components['premise'] ?? '';
    if (premise.isNotEmpty) {
      return premise;
    }

    // Strategy 4: Extract from formatted address
    return _extractStreetFromFormatted(formattedAddress);
  }

  /// Extract street info from formatted address as fallback
  String _extractStreetFromFormatted(String formattedAddress) {
    if (formattedAddress.isEmpty) return '';

    final parts = formattedAddress.split(',');
    if (parts.isNotEmpty) {
      final firstPart = parts[0].trim();
      // Remove apartment info if present
      final cleanStreet = firstPart.replaceAll(
        RegExp(r'\s+(apt|apartment|unit|suite|#).*$', caseSensitive: false),
        '',
      );
      return cleanStreet;
    }

    return '';
  }

  /// Extract apartment/unit information with multiple strategies
  Map<String, String> _extractApartmentInfoRobust(
    Map<String, String> components,
    String formattedAddress,
  ) {
    final result = <String, String>{};

    // Strategy 1: Check subpremise component
    final subpremise = components['subpremise'] ?? '';
    if (subpremise.isNotEmpty) {
      result['apartment'] = subpremise;
      return result;
    }

    // Strategy 2: Parse from formatted address
    final apartmentFromFormatted = _extractApartmentFromFormatted(
      formattedAddress,
    );
    if (apartmentFromFormatted.isNotEmpty) {
      result['apartment'] = apartmentFromFormatted;
      return result;
    }

    return result;
  }

  /// Enhanced apartment extraction from formatted address
  String _extractApartmentFromFormatted(String formattedAddress) {
    final patterns = [
      RegExp(
        r'(?:apt|apartment|unit|suite|ste|#)\s*([a-zA-Z0-9-]+)',
        caseSensitive: false,
      ),
      RegExp(r'(\d+)-([a-zA-Z0-9]+)(?:\s|,|$)'), // e.g., "123-4A"
      RegExp(r',\s*([a-zA-Z0-9-]+)(?:\s|,|$)'), // e.g., "123 Main St, 4A"
      RegExp(
        r'\s+([a-zA-Z]\d*|\d+[a-zA-Z])(?:\s|,|$)',
      ), // e.g., "123 Main St A2"
    ];

    for (int i = 0; i < patterns.length; i++) {
      final pattern = patterns[i];
      final match = pattern.firstMatch(formattedAddress);
      if (match != null) {
        if (i == 1 && match.groupCount >= 2) {
          return match.group(2) ?? '';
        } else {
          final apartment = match.group(match.groupCount) ?? '';
          // Validate it's not a ZIP code or other number
          if (apartment.length <= 10 &&
              !RegExp(r'^\d{5}$').hasMatch(apartment)) {
            return apartment;
          }
        }
      }
    }

    return '';
  }

  /// Get city with multiple fallback strategies
  String _getCityWithFallbacks(Map<String, String> components) {
    // Priority order for city identification
    final cityKeys = [
      'locality',
      'sublocality_level_1',
      'sublocality',
      'administrative_area_level_3',
      'administrative_area_level_2',
    ];

    for (final key in cityKeys) {
      final city = components[key] ?? '';
      if (city.isNotEmpty) {
        return city;
      }
    }

    return '';
  }

  /// Build ZIP code with suffix if available
  String _buildZipCode(Map<String, String> components) {
    final zipCode = components['postal_code'] ?? '';
    final zipSuffix = components['postal_code_suffix'] ?? '';

    if (zipCode.isNotEmpty && zipSuffix.isNotEmpty) {
      return '$zipCode-$zipSuffix';
    }

    return zipCode;
  }

  /// Fallback address data builder for when robust parsing fails
  AddressFormData _buildFallbackAddressData(
    Map<String, dynamic> result,
    LatLng position,
  ) {
    final formattedAddress =
        result['formatted_address']?.toString() ?? 'Unknown address';
    final parts = formattedAddress.split(',').map((s) => s.trim()).toList();

    return AddressFormData(
      fullAddress: formattedAddress,
      street1: parts.isNotEmpty ? parts[0] : '',
      street2: '',
      city: parts.length > 1 ? parts[1] : '',
      state: parts.length > 2 ? _getFullStateNameFromPart(parts[2]) : '',
      zipCode: parts.length > 2 ? _extractZipFromPart(parts[2]) : '',
      apartmentNumber: '',
      coordinates: position,
    );
  }

  /// Extract and convert state from formatted address part
  String _getFullStateNameFromPart(String part) {
    final match = RegExp(r'([A-Z]{2})\s+\d{5}').firstMatch(part);
    if (match != null) {
      return _getFullStateName(match.group(1)!);
    }

    // Try to extract full state name if present
    final stateMatch = RegExp(r'([A-Za-z\s]+)\s+\d{5}').firstMatch(part);
    if (stateMatch != null) {
      final stateName = stateMatch.group(1)!.trim();
      return _validateAndConvertStateName(stateName);
    }

    return '';
  }

  String _extractZipFromPart(String part) {
    final match = RegExp(r'(\d{5}(?:-\d{4})?)').firstMatch(part);
    return match?.group(1) ?? '';
  }

  static double metersToMiles(double meters) => meters / 1609.34;
  static double milesToMeters(double miles) => miles * 1609.34;

  void dispose() {
    _searchDebounceTimer?.cancel();
  }
}

class AddressSuggestion {
  final String displayName;
  final LatLng coordinates;
  final Map<String, String> addressDetails;
  final String? placeId;
  final String formattedAddress;

  AddressSuggestion({
    required this.displayName,
    required this.coordinates,
    required this.addressDetails,
    this.placeId,
    this.formattedAddress = '',
  });

  factory AddressSuggestion.fromJson(Map<String, dynamic> json) {
    return AddressSuggestion(
      displayName: json['description'] ?? '',
      coordinates: LatLng(
        double.tryParse(json['geometry']['location']['lat'].toString()) ?? 0.0,
        double.tryParse(json['geometry']['location']['lng'].toString()) ?? 0.0,
      ),
      addressDetails: Map<String, String>.from(json['address_details'] ?? {}),
      placeId: json['place_id'],
      formattedAddress: json['formatted_address'] ?? '',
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
