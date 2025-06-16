import 'package:dio/dio.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/utils/global_variables.dart';

class AppointmentService {
  final Dio _dio = Dio();
  final AuthStorage _storage = AuthStorage();

  /// Posts a new appointment to the /appointments endpoint
  Future<Map<String, dynamic>> createAppointment(
    Map<String, dynamic> data,
  ) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.post(
        '$apiBaseUrl/appointments',
        data: data,
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Appointment created',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to create appointment',
        };
      }
    } on DioException catch (e) {
      print('error: $e');
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error',
      };
    } catch (e) {
      return {'success': false, 'message': 'Unexpected error'};
    }
  }

  /// Fetches all appointments from the /appointments endpoint
  Future<Map<String, dynamic>> fetchAppointments({
    required String userType,
    required String appointmentSlotStatus,
    String? appointmentApprovalStatus,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }

    String queryParams =
        'userType=$userType&appointmentSlotStatus=$appointmentSlotStatus';
    if (appointmentApprovalStatus != null && appointmentApprovalStatus != '') {
      queryParams += '&appointmentApprovalStatus=$appointmentApprovalStatus';
    }

    try {
      final response = await _dio.get(
        '$apiBaseUrl/appointments?$queryParams',
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch appointments',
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

  /// Cancels an appointment by sending a PATCH request to /appointments/:id/cancel
  Future<Map<String, dynamic>> cancelAppointment(
    String appointmentId, {
    required String userType,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.patch(
        '$apiBaseUrl/appointments/$appointmentId/cancel?userType=$userType',
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Appointment cancelled',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to cancel appointment',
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

  /// Fetches a specific appointment by ID from the /appointments/:id endpoint
  Future<Map<String, dynamic>> fetchAppointmentById(
    String appointmentId, {
    required String userType,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.get(
        '$apiBaseUrl/appointments/$appointmentId?userType=$userType',
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch appointment',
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

  /// Changes the status of an appointment by sending a PATCH request to /appointments/:id/change-status
  Future<Map<String, dynamic>> changeAppointmentStatus(
    String appointmentId, {
    required String newStatus,
    required String userType,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.patch(
        '$apiBaseUrl/appointments/$appointmentId/change-status?userType=$userType',
        data: {'status': newStatus},
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Status updated',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to update status',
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

  /// Changes the status of an appointment by sending a PATCH request to /appointments/:id/change-status
  Future<Map<String, dynamic>> changeAppointmentApprovalStatus(
    String appointmentId, {
    required String newApprovalStatus,
    required String userType,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.patch(
        '$apiBaseUrl/appointments/$appointmentId/change-approval-status?userType=$userType',
        data: {'approval_status': newApprovalStatus},
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Approval status updated',
        };
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ?? 'Failed to update approval status',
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
