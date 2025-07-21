import 'dart:io';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/file_service.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:leaf_em/utils/global_variables.dart';

class DisputeService {
  // Use the centralized HTTP client instead of creating a new Dio instance
  final Dio _dio = HttpClient.instance.dio;
  final HttpClient _httpClient = HttpClient.instance;
  final AuthStorage _storage = AuthStorage();
  final FileService _fileService = FileService();

  /// Creates a new dispute by posting to the /disputes endpoint
  /// First uploads images and then submits the dispute with image IDs
  Future<Map<String, dynamic>> createDispute({
    required String appointmentId,
    required String category,
    required String title,
    required String description,
    required List<String> imagePaths,
    String? resolutionNotes,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }

    try {
      List<String> imageIds = [];

      // Upload images first if any are provided
      if (imagePaths.isNotEmpty) {
        // Convert image paths to File objects
        final files = imagePaths.map((path) => File(path)).toList();

        // Upload files using FileService
        final uploadResult = await _fileService.uploadFiles(files);

        if (uploadResult['success'] != true) {
          return {
            'success': false,
            'message': uploadResult['message'] ?? 'Failed to upload images',
          };
        }

        // Extract image IDs from upload response
        final List<dynamic> uploadedFiles =
            uploadResult['data'] as List<dynamic>;
        imageIds = uploadedFiles.map((file) => file['id'].toString()).toList();
      }

      // Create dispute with image IDs
      final response = await _dio.post(
        '$apiBaseUrl/disputes',
        data: {
          'appointment_id': appointmentId,
          'category': category,
          'title': title,
          'description': description,
          'images': imageIds,
          if (resolutionNotes != null) 'resolution_notes': resolutionNotes,
        },
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Dispute created successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to create dispute',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error',
      };
    } catch (e) {
      return {'success': false, 'message': 'Unexpected error: ${e.toString()}'};
    }
  }

  /// Fetches all disputes for the current user
  Future<Map<String, dynamic>> fetchDisputes() async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }

    try {
      final response = await _dio.get(
        '$apiBaseUrl/disputes',
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message':
              response.data['message'] ?? 'Disputes fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch disputes',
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

  /// Fetches a specific dispute by ID
  Future<Map<String, dynamic>> fetchDisputeById(String disputeId) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }

    try {
      final response = await _dio.get(
        '$apiBaseUrl/disputes/$disputeId',
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Dispute fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch dispute',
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

  /// Updates a dispute
  Future<Map<String, dynamic>> updateDispute({
    required String disputeId,
    String? title,
    String? description,
    String? resolutionNotes,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }

    try {
      final Map<String, dynamic> data = {};
      if (title != null) data['title'] = title;
      if (description != null) data['description'] = description;
      if (resolutionNotes != null) data['resolution_notes'] = resolutionNotes;

      final response = await _dio.patch(
        '$apiBaseUrl/disputes/$disputeId',
        data: data,
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Dispute updated successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to update dispute',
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

  /// Checks if a dispute already exists for the given appointment
  Future<Map<String, dynamic>> checkDisputeExists(String appointmentId) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }

    try {
      final response = await _dio.get(
        '$apiBaseUrl/disputes/$appointmentId/check-disputed',
        options: _httpClient.getAuthOptions(),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'exists': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Dispute already exists',
        };
      } else {
        return {
          'success': false,
          'exists': false,
          'message':
              response.data['message'] ?? 'Failed to check dispute status',
        };
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return {
          'success': true,
          'exists': false,
          'message': 'No dispute exists for this appointment',
        };
      }
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error',
      };
    } catch (e) {
      return {'success': false, 'message': 'Unexpected error: ${e.toString()}'};
    }
  }

  /// Submits a response to a dispute
  /// First uploads images and then submits the response with image IDs
  Future<Map<String, dynamic>> submitDisputeResponse({
    required String disputeId,
    required String response,
    required List<String> imagePaths,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }

    try {
      List<String> imageIds = [];

      // Upload images first if any are provided
      if (imagePaths.isNotEmpty) {
        // Convert image paths to File objects
        final files = imagePaths.map((path) => File(path)).toList();

        // Upload files using FileService
        final uploadResult = await _fileService.uploadFiles(files);

        if (uploadResult['success'] != true) {
          return {
            'success': false,
            'message': uploadResult['message'] ?? 'Failed to upload images',
          };
        }

        // Extract image IDs from upload response
        final List<dynamic> uploadedFiles =
            uploadResult['data'] as List<dynamic>;
        imageIds = uploadedFiles.map((file) => file['id'].toString()).toList();
      }

      // Submit response with image IDs
      final responseData = await _dio.post(
        '$apiBaseUrl/disputes/$disputeId/response',
        data: {
          'response': response,
          if (imageIds.isNotEmpty) 'images': imageIds,
        },
        options: _httpClient.getAuthOptions(),
      );

      if (responseData.statusCode == 200 || responseData.statusCode == 201) {
        return {
          'success': true,
          'data': responseData.data['data'] ?? responseData.data,
          'message':
              responseData.data['message'] ?? 'Response submitted successfully',
        };
      } else {
        return {
          'success': false,
          'message':
              responseData.data['message'] ?? 'Failed to submit response',
        };
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error',
      };
    } catch (e) {
      return {'success': false, 'message': 'Unexpected error: ${e.toString()}'};
    }
  }
}
