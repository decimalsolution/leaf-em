import 'package:dio/dio.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:leaf_em/utils/global_variables.dart';

class AppointmentService {
  // Use the centralized HTTP client instead of creating a new Dio instance
  final Dio _dio = HttpClient.instance.dio;
  final HttpClient _httpClient = HttpClient.instance;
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
        options: _httpClient.getAuthOptions(),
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
    String? cancelledBy,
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
    if (cancelledBy != null && cancelledBy != '') {
      queryParams += '&cancelledBy=$cancelledBy';
    }

    try {
      final response = await _dio.get(
        '$apiBaseUrl/appointments?$queryParams',
        options: _httpClient.getAuthOptions(),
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
    required bool rejectAll,
    String? cancellationReason,
    bool? isCancellationCall,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      String url =
          '$apiBaseUrl/appointments/$appointmentId/cancel?rejectAll=$rejectAll';
      if (isCancellationCall != null && isCancellationCall == true) {
        url =
            '$apiBaseUrl/appointments/$appointmentId/cancel?is_cancellation_call=true';
      }
      final response = await _dio.patch(
        url,
        data:
            cancellationReason != null
                ? {'cancellation_reason': cancellationReason}
                : null,
        options: _httpClient.getAuthOptions(),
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
        options: _httpClient.getAuthOptions(),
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
        options: _httpClient.getAuthOptions(),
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

  /// Fetches checkout images for a specific appointment from /appointments/:id/checkout-images
  Future<Map<String, dynamic>> fetchCheckoutImages(String appointmentId) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.get(
        '$apiBaseUrl/appointments/$appointmentId/checkout-images',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message':
              response.data['message'] ??
              'Checkout images fetched successfully',
        };
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ?? 'Failed to fetch checkout images',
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
    required bool acceptAll,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.patch(
        '$apiBaseUrl/appointments/$appointmentId/change-approval-status?userType=$userType&acceptAll=$acceptAll',
        data: {'approval_status': newApprovalStatus},
        options: _httpClient.getAuthOptions(),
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

  /// Checks in to an appointment by sending a PATCH request to /appointments/:id/check-in
  Future<Map<String, dynamic>> checkInAppointment(
    String appointmentId, {
    required String userType,
    required double latitude,
    required double longitude,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.patch(
        '$apiBaseUrl/appointments/$appointmentId/check-in?userType=$userType',
        data: {'latitude': latitude, 'longitude': longitude},
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Checked in successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to check in',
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

  /// Checks out of an appointment by sending a PATCH request to /appointments/:id/check-out
  Future<Map<String, dynamic>> checkOutAppointment(
    String appointmentId, {
    required List<String> imageIds,
    String? userType,
    String? comment,
    required double latitude,
    required double longitude,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      Map<String, dynamic> data = {'image_ids': imageIds};
      if (comment != null && comment.trim().isNotEmpty) {
        data['comment'] = comment;
      }
      data['latitude'] = latitude;
      data['longitude'] = longitude;
      final response = await _dio.patch(
        '$apiBaseUrl/appointments/$appointmentId/check-out${userType != null ? '?userType=$userType' : ''}',
        data: data,
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Checked out successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to check out',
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

  /// Reschedules an appointment by sending a PATCH request to /appointments/:id/reschedule
  Future<Map<String, dynamic>> rescheduleAppointment(
    String appointmentId, {
    required Map<String, dynamic> body,
    required String userType,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.patch(
        '$apiBaseUrl/appointments/$appointmentId/reschedule?userType=$userType',
        data: body,
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Appointment rescheduled',
        };
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ?? 'Failed to reschedule appointment',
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

  /// Submits a review for an appointment by sending a POST request to /appointments/:id/review
  Future<Map<String, dynamic>> submitReview(
    String appointmentId, {
    required String revieweeId,
    required int rating,
    required String review,
    required String subject,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.post(
        '$apiBaseUrl/appointments/$appointmentId/review',
        data: {
          'appointment_id': appointmentId,
          'reviewee_id': revieweeId,
          'rating': rating,
          'review': review,
          'subject': subject,
        },
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message':
              response.data['message'] ?? 'Review submitted successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to submit review',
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

  /// Fetches a review for an appointment and reviewee by sending a GET request to /reviews/:appointmentId/:revieweeId
  Future<Map<String, dynamic>> fetchReview({
    required String appointmentId,
    required String revieweeId,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.get(
        '$apiBaseUrl/reviews/$appointmentId/$revieweeId',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Fetched review successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch review',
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

  /// Fetches all reviews for the current user from the /reviews/my-reviews endpoint
  Future<Map<String, dynamic>> fetchMyReviews() async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.get(
        '$apiBaseUrl/reviews/my-reviews',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Fetched reviews successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch reviews',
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

  /// Fetches appointment stats from the /appointments/stats endpoint
  Future<Map<String, dynamic>> fetchAppointmentStats({
    required String userType,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.get(
        '$apiBaseUrl/appointments/stats/$userType',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        print(response.data);
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Fetched stats successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch stats',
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

  /// Negotiates the price for an appointment by sending a PATCH request to /appointments/:id/negotiate-price
  Future<Map<String, dynamic>> negotiateAppointmentPrice(
    String appointmentId, {
    required String userType,
    required List<Map<String, dynamic>> updatedServiceSummaries,
    required bool acceptAll,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.patch(
        '$apiBaseUrl/appointments/$appointmentId/negotiate-price?userType=$userType',
        data: {
          'appointment_slot_service_summaries': updatedServiceSummaries,
          'accept_all': acceptAll,
        },
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Price negotiation sent',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to negotiate price',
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

  /// Fetches negotiations for an appointment by sending a GET request to /appointments/:id/negotiations
  Future<Map<String, dynamic>> fetchAppointmentNegotiations(
    String appointmentId,
  ) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.get(
        '$apiBaseUrl/appointments/$appointmentId/negotiations',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message':
              response.data['message'] ?? 'Fetched negotiations successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch negotiations',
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

  /// Accepts negotiation for an appointment by sending a PATCH request to /appointments/:id/accept-negotiation
  Future<Map<String, dynamic>> acceptAppointmentNegotiation(
    String appointmentId,
  ) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.patch(
        '$apiBaseUrl/appointments/$appointmentId/accept-negotiation',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message':
              response.data['message'] ?? 'Negotiation accepted successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to accept negotiation',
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

  /// Fetches the current status for a specific appointment from the /appointments/:id/status endpoint
  Future<Map<String, dynamic>> fetchAppointmentStatus(
    String appointmentId,
  ) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.get(
        '$apiBaseUrl/appointments/$appointmentId/status',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Fetched status successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch status',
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

  /// Fetches plants for a specific appointment by sending a GET request to /appointments/:id/plants
  Future<Map<String, dynamic>> fetchAppointmentPlants(
    String appointmentId,
  ) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.get(
        '$apiBaseUrl/appointments/$appointmentId/plants',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Fetched plants successfully',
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

  /// Submits general feedback by sending a POST request to the review endpoint without appointment/reviewee IDs
  Future<Map<String, dynamic>> submitFeedback({
    required int rating,
    required String review,
    required String subject,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.post(
        '$apiBaseUrl/reviews',
        data: {'rating': rating, 'review': review, 'subject': subject},
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message':
              response.data['message'] ?? 'Feedback submitted successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to submit feedback',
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

  /// Fetches recurring appointments by group ID from the /appointments/recurring-appointments/:recurring_group_id endpoint
  Future<Map<String, dynamic>> fetchRecurringAppointments(
    String recurringGroupId,
  ) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.get(
        '$apiBaseUrl/appointments/recurring-appointments/$recurringGroupId',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message':
              response.data['message'] ??
              'Fetched recurring appointments successfully',
        };
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ??
              'Failed to fetch recurring appointments',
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

  /// Submits a tip for an appointment by sending a POST request to /appointments/:id/tip-sitter
  Future<Map<String, dynamic>> submitTip(
    String appointmentId, {
    required String cardId,
    required double amount,
  }) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.post(
        '$apiBaseUrl/appointments/$appointmentId/tip-sitter',
        data: {'card_id': cardId, 'amount': amount},
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message': response.data['message'] ?? 'Tip submitted successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to submit tip',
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

  /// Fetches rescheduling charges for an appointment by sending a GET request to /appointments/:id/rescheduling-charges
  Future<Map<String, dynamic>> fetchReschedulingCharges(
    String appointmentId,
  ) async {
    final accessToken = _storage.accessToken;
    if (accessToken == null) {
      return {'success': false, 'message': 'No access token'};
    }
    try {
      final response = await _dio.get(
        '$apiBaseUrl/appointments/$appointmentId/rescheduling-charges',
        options: _httpClient.getAuthOptions(),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['data'] ?? response.data,
          'message':
              response.data['message'] ??
              'Fetched rescheduling charges successfully',
        };
      } else {
        return {
          'success': false,
          'message':
              response.data['message'] ??
              'Failed to fetch rescheduling charges',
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

  /// Fetches appointment data for the Book Again flow, returning all necessary fields for preselection
  Future<Map<String, dynamic>> fetchAppointmentForBookAgain(
    String appointmentId, {
    required String userType,
  }) async {
    final result = await fetchAppointmentById(
      appointmentId,
      userType: userType,
    );
    if (result['success'] != true || result['data'] == null) {
      return {
        'success': false,
        'message': result['message'] ?? 'Failed to fetch appointment',
      };
    }
    final data = result['data'];
    // Extract relevant fields for preselection
    return {
      'success': true,
      'data': {
        'id': data['id'] ?? data['_id'],
        'services': data['services'] ?? [],
        'equipments': data['equipments'] ?? [],
        'plants': data['appointmentSlotPlants'] ?? [],
        'address': data['address'],
        'plantSitter': data['plantSitter'],
        'plantParent': data['plantParent'],
        'appointmentType': data['appointmentType'],
        'appointmentSlot': data['appointmentSlot'],
        'fees': data['fees'],
        'totals': data['totals'],
        'customChemicalEquipment': data['customChemicalEquipment'] ?? [],
        'isRecurring': data['isRecurring'] ?? false,
        'summary': data['summary'],
      },
    };
  }
}
