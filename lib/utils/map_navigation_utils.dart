import 'package:url_launcher/url_launcher.dart';

class MapNavigationUtils {
  /// Opens Google Maps with the specified latitude and longitude coordinates
  ///
  /// [latitude] - The latitude coordinate (double or String)
  /// [longitude] - The longitude coordinate (double or String)
  /// [label] - Optional label for the location
  ///
  /// Returns true if the map was opened successfully, false otherwise
  static Future<bool> openGoogleMaps(
    dynamic latitude,
    dynamic longitude, {
    String? label,
  }) async {
    try {
      // Convert to double if needed
      final lat = latitude is String ? double.tryParse(latitude) : latitude;
      final lng = longitude is String ? double.tryParse(longitude) : longitude;

      if (lat == null || lng == null) {
        print('Invalid coordinates: lat=$latitude, lng=$longitude');
        return false;
      }

      // Create Google Maps URL with coordinates
      String url = 'https://www.google.com/maps?q=$lat,$lng';

      // Add label if provided
      if (label != null && label.isNotEmpty) {
        url += '&q=$lat,$lng+(${Uri.encodeComponent(label)})';
      }

      // Check if URL can be launched
      if (await canLaunch(url)) {
        await launch(url);
        return true;
      } else {
        print('Could not launch Google Maps URL: $url');
        return false;
      }
    } catch (e) {
      print('Error opening Google Maps: $e');
      return false;
    }
  }

  /// Opens Google Maps with coordinates from a LatLng object
  static Future<bool> openGoogleMapsFromLatLng(
    dynamic latLng, {
    String? label,
  }) async {
    if (latLng == null) return false;

    // Handle different LatLng types
    double? lat, lng;
    if (latLng is Map) {
      lat =
          latLng['lat'] is num
              ? latLng['lat'].toDouble()
              : double.tryParse(latLng['lat']?.toString() ?? '');
      lng =
          latLng['lng'] is num
              ? latLng['lng'].toDouble()
              : double.tryParse(latLng['lng']?.toString() ?? '');
    } else if (latLng.toString().contains(',')) {
      // Handle string format like "40.7128,-74.0060"
      final parts = latLng.toString().split(',');
      if (parts.length == 2) {
        lat = double.tryParse(parts[0].trim());
        lng = double.tryParse(parts[1].trim());
      }
    }

    if (lat == null || lng == null) {
      print('Could not extract coordinates from: $latLng');
      return false;
    }

    return openGoogleMaps(lat, lng, label: label);
  }

  /// Extracts coordinates from appointment data
  static Map<String, dynamic>? extractCoordinatesFromAppointment(
    Map<String, dynamic>? appointmentData,
  ) {
    if (appointmentData == null) return null;

    // Try different possible coordinate field names
    final address = appointmentData['address'];
    if (address != null && address['coordinates'] != null) {
      final coords = address['coordinates'];
      if (coords['lat'] != null && coords['lng'] != null) {
        return {
          'lat': coords['lat'],
          'lng': coords['lng'],
          'address': _formatAddress(address),
        };
      }
    }

    // Try direct latitude/longitude fields
    final lat =
        appointmentData['latitude'] ?? appointmentData['location_latitude'];
    final lng =
        appointmentData['longitude'] ?? appointmentData['location_longitude'];

    if (lat != null && lng != null) {
      return {'lat': lat, 'lng': lng, 'address': _formatAddress(address)};
    }

    return null;
  }

  /// Formats address from appointment data
  static String _formatAddress(Map<String, dynamic>? address) {
    if (address == null) return '';

    final parts = <String>[];

    if (address['streetAddress'] != null) {
      parts.add(address['streetAddress']);
    }
    if (address['apartmentNo'] != null &&
        address['apartmentNo'].toString().isNotEmpty) {
      parts.add(address['apartmentNo'].toString());
    }
    if (address['city'] != null) {
      parts.add(address['city']);
    }
    if (address['state'] != null) {
      parts.add(address['state']);
    }

    return parts.join(', ');
  }
}
