import 'package:dio/dio.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/services/auth_storage.dart';

class QuizService {
  final Dio _dio = Dio();
  final AuthStorage _storage = AuthStorage();

  Future<Map<String, dynamic>> fetchQuizQuestions() async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }
      final response = await _dio.get(
        '$apiBaseUrl/quizzes/questions',
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'],
          'message': response.data['message'] ?? 'Fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch questions',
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

  Future<Map<String, dynamic>> submitQuiz({
    required List<Map<String, String>> answers,
    int? timeElapsed,
  }) async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }
      final payload = {
        'answers': answers,
        if (timeElapsed != null) 'time_elapsed': timeElapsed,
      };
      final response = await _dio.post(
        '$apiBaseUrl/quizzes/submit',
        data: payload,
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': response.data['data'],
          'message': response.data['message'] ?? 'Submitted successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to submit quiz',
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

  Future<Map<String, dynamic>> fetchQuizAttempts() async {
    try {
      final accessToken = _storage.accessToken;
      if (accessToken == null) {
        return {'success': false, 'message': 'No access token'};
      }
      final response = await _dio.get(
        '$apiBaseUrl/quizzes/attempts',
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'],
          'message': response.data['message'] ?? 'Fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch attempts',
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
