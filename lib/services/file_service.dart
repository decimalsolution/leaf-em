import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

class FileService {
  // Use the centralized HTTP client instead of creating a new Dio instance
  final Dio _dio = HttpClient.instance.dio;
  final AuthStorage _storage = AuthStorage();

  /// Uploads multiple files to the /files endpoint.
  /// Returns a map with 'success', 'data', and 'message' keys.
  Future<Map<String, dynamic>> uploadFiles(List<File> files) async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }
      // Supported image extensions
      final imageExtensions = [
        'jpg',
        'jpeg',
        'png',
        'webp',
        'heic',
        'tiff',
        'gif',
        'bmp',
      ];
      List<MultipartFile> multipartFiles = await Future.wait(
        files.map((file) async {
          final ext = file.path.split('.').last.toLowerCase();
          if (imageExtensions.contains(ext)) {
            // Compress image
            final compressedBytes = await FlutterImageCompress.compressWithFile(
              file.path,
              minWidth: 1080,
              minHeight: 1080,
              quality: 80,
              format: _getCompressFormat(ext),
            );
            if (compressedBytes != null) {
              return MultipartFile.fromBytes(
                compressedBytes,
                filename: file.path.split('/').last,
                contentType: _getContentType(ext),
              );
            }
          }
          // Fallback: upload original file
          return await MultipartFile.fromFile(
            file.path,
            filename: file.path.split('/').last,
          );
        }).toList(),
      );
      FormData formData = FormData.fromMap({"files": multipartFiles});
      final response = await _dio.post(
        "$apiBaseUrl/files/upload",
        data: formData,
        options: Options(
          headers: {
            "Content-Type": "multipart/form-data",
            "Authorization": "Bearer $accessToken",
          },
        ),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Files uploaded successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to upload files',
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

  /// Returns the appropriate CompressFormat for a given file extension.
  CompressFormat _getCompressFormat(String ext) {
    switch (ext) {
      case 'png':
        return CompressFormat.png;
      case 'heic':
        return CompressFormat.heic;
      case 'webp':
        return CompressFormat.webp;
      case 'gif':
        return CompressFormat.jpeg; // GIF not supported, fallback to jpeg
      case 'bmp':
        return CompressFormat.jpeg; // BMP not supported, fallback to jpeg
      default:
        return CompressFormat.jpeg;
    }
  }

  /// Returns the appropriate MediaType for a given file extension.
  MediaType? _getContentType(String ext) {
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');
      case 'png':
        return MediaType('image', 'png');
      case 'webp':
        return MediaType('image', 'webp');
      case 'heic':
        return MediaType('image', 'heic');
      case 'tiff':
        return MediaType('image', 'tiff');
      case 'gif':
        return MediaType('image', 'gif');
      case 'bmp':
        return MediaType('image', 'bmp');
      default:
        return null;
    }
  }
}
