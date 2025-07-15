import 'package:dio/dio.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/plant-models/plant.dart';

class PlantService {
  // Use the centralized HTTP client instead of creating a new Dio instance
  final Dio _dio = HttpClient.instance.dio;
  final HttpClient _httpClient = HttpClient.instance;
  final AuthService _authService = AuthService();

  Future<Map<String, dynamic>> createPlant({
    String? plantImageId,
    String? plantCategory,
    required String name,
    String? description,
    String? plantLocation,
    String? careInstructions,
    String? addressId,
  }) async {
    try {
      final accessToken = _authService.getAccessToken();
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }

      final data = <String, dynamic>{'name': name};

      // Add optional fields only if they're not null or empty
      if (plantImageId != null && plantImageId.isNotEmpty) {
        data['plant_image_id'] = plantImageId;
      }
      if (plantCategory != null && plantCategory.isNotEmpty) {
        data['plant_category'] = plantCategory;
      }
      if (description != null && description.isNotEmpty) {
        data['description'] = description;
      }
      if (plantLocation != null && plantLocation.isNotEmpty) {
        data['plant_location'] = plantLocation;
      }
      if (careInstructions != null && careInstructions.isNotEmpty) {
        data['care_instructions'] = careInstructions;
      }
      if (addressId != null && addressId.isNotEmpty) {
        data['address_id'] = addressId;
      }

      final response = await _dio.post(
        '$apiBaseUrl/plants',
        options: _httpClient.getAuthOptions(),
        data: data,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'data': response.data['data']};
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to create plant',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error',
      };
    } catch (e) {
      return {'success': false, 'message': 'Unexpected error'};
    }
  }

  Future<Map<String, dynamic>> updatePlant({
    required String plantId,
    String? plantImageId,
    String? plantCategory,
    String? name,
    String? description,
    String? plantLocation,
    String? careInstructions,
    String? addressId,
  }) async {
    try {
      final accessToken = _authService.getAccessToken();
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }

      final data = <String, dynamic>{};

      // Add fields only if they're not null or empty
      if (name != null && name.isNotEmpty) {
        data['name'] = name;
      }
      if (plantImageId != null && plantImageId.isNotEmpty) {
        data['plant_image_id'] = plantImageId;
      }
      if (plantCategory != null && plantCategory.isNotEmpty) {
        data['plant_category'] = plantCategory;
      }
      if (description != null && description.isNotEmpty) {
        data['description'] = description;
      }
      if (plantLocation != null && plantLocation.isNotEmpty) {
        data['plant_location'] = plantLocation;
      }
      if (careInstructions != null && careInstructions.isNotEmpty) {
        data['care_instructions'] = careInstructions;
      }
      if (addressId != null && addressId.isNotEmpty) {
        data['address_id'] = addressId;
      }

      final response = await _dio.patch(
        '$apiBaseUrl/plants/$plantId',
        options: _httpClient.getAuthOptions(),
        data: data,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'data': response.data['data']};
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to update plant',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error',
      };
    } catch (e) {
      return {'success': false, 'message': 'Unexpected error'};
    }
  }

  Future<Map<String, dynamic>> fetchPlants() async {
    try {
      final accessToken = _authService.getAccessToken();
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }

      final response = await _dio.get(
        '$apiBaseUrl/plants',
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? response.data;

        final List<Plant> plants =
            data.map((plantJson) {
              return Plant(
                id: plantJson['id']?.toString(),
                name: plantJson['name'] ?? '',
                description: '', // Not available in current API response
                imagePath:
                    plantJson['plantImage'] != null
                        ? plantJson['plantImage']['url']
                        : null,
                address: plantJson['address']?.toString(),
                location: plantJson['summary']?['locationLabel'],
                careInstructions: '', // Not available in current API response
                category: plantJson['summary']?['categoryLabel'],
              );
            }).toList();

        return {
          'success': true,
          'data': plants,
          'message': response.data['message'] ?? 'Fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch plants',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error',
      };
    } catch (e) {
      return {'success': false, 'message': 'Unexpected error'};
    }
  }

  Future<Map<String, dynamic>> fetchPlantById(String plantId) async {
    try {
      final accessToken = _authService.getAccessToken();
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }

      final response = await _dio.get(
        '$apiBaseUrl/plants/$plantId',
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        final plantJson = response.data['data'] ?? response.data;

        return {
          'success': true,
          'data': plantJson,
          'message': response.data['message'] ?? 'Plant fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch plant',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error',
      };
    } catch (e) {
      return {'success': false, 'message': 'Unexpected error'};
    }
  }

  Future<Map<String, dynamic>> deletePlant(String plantId) async {
    try {
      final accessToken = _authService.getAccessToken();
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }

      final response = await _dio.delete(
        '$apiBaseUrl/plants/$plantId',
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return {
          'success': true,
          'message': response.data?['message'] ?? 'Plant deleted successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to delete plant',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error',
      };
    } catch (e) {
      return {'success': false, 'message': 'Unexpected error'};
    }
  }
}
