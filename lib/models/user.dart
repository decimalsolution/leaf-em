import 'media.dart';

class User {
  final String id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final DateTime? emailVerifiedAt;
  final String? phoneNumber;
  final String password;
  final double? avgRating;
  final int? totalReviews;
  final String? stripeCustomerId;
  final String role;
  final String status;
  final List<String>? gender;
  final DateTime? dateOfBirth;
  final String? aboutMe;
  final int? experience;
  final Media? profileImageId;
  final Media? backgroundImageId;
  final DateTime? passwordResetAt;
  final bool isActive;
  final bool? isOnline;
  final bool isVerified;
  final String? verifiedType;
  final String? timeZone;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final bool isOnboarded;
  final List<String>? skills;
  final String? couponCode;
  final bool tosAccepted;
  final String? countryId;
  final String? stateId;
  final String? cityId;
  final String? zipCode;
  final String? streetAddress;
  final String? checkrCandidateId;
  final String? stripeAccountId;
  final bool isCheckerStatus;
  final String currentStep;
  final int recentAttempts;
  final DateTime? lastAttemptTime;

  User({
    required this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.emailVerifiedAt,
    this.phoneNumber,
    required this.password,
    this.avgRating,
    this.totalReviews,
    this.stripeCustomerId,
    required this.role,
    required this.status,
    this.gender,
    this.dateOfBirth,
    this.aboutMe,
    this.experience,
    this.profileImageId,
    this.backgroundImageId,
    this.passwordResetAt,
    required this.isActive,
    this.isOnline,
    required this.isVerified,
    this.verifiedType,
    this.timeZone,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.isOnboarded,
    this.skills,
    this.couponCode,
    required this.tosAccepted,
    this.countryId,
    this.stateId,
    this.cityId,
    this.zipCode,
    this.streetAddress,
    this.checkrCandidateId,
    this.stripeAccountId,
    required this.isCheckerStatus,
    required this.currentStep,
    this.recentAttempts = 0,
    this.lastAttemptTime,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id']?.toString() ?? '',
      firstName: json['first_name'],
      lastName: json['last_name'],
      email: json['email'],
      emailVerifiedAt:
          json['email_verified_at'] != null
              ? DateTime.tryParse(json['email_verified_at'])
              : null,
      phoneNumber: json['phone_number'],
      password: json['password'] ?? '',
      avgRating:
          json['avg_rating'] != null
              ? (json['avg_rating'] as num).toDouble()
              : null,
      totalReviews: json['total_reviews'],
      stripeCustomerId: json['stripe_customer_id'],
      role: json['role'] ?? '',
      status: json['status'] ?? '',
      gender:
          json['gender'] != null
              ? (json['gender'] is List
                  ? List<String>.from(json['gender'])
                  : [json['gender'].toString()])
              : null,
      dateOfBirth:
          json['date_of_birth'] != null
              ? DateTime.tryParse(json['date_of_birth'])
              : null,
      aboutMe: json['about_me'],
      experience: json['experience'],
      profileImageId:
          json['profile_image_id'] != null && json['profile_image_id'] is Map
              ? Media.fromJson(json['profile_image_id'])
              : null,
      backgroundImageId:
          json['background_image_id'] != null &&
                  json['background_image_id'] is Map
              ? Media.fromJson(json['background_image_id'])
              : null,
      passwordResetAt:
          json['password_reset_at'] != null
              ? DateTime.tryParse(json['password_reset_at'])
              : null,
      isActive: json['is_active'] ?? false,
      isOnline: json['is_online'],
      isVerified: json['is_verified'] ?? false,
      verifiedType: json['verified_type'],
      timeZone: json['time_zone'],
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toString(),
      ),
      updatedAt: DateTime.parse(
        json['updated_at'] ?? DateTime.now().toString(),
      ),
      deletedAt:
          json['deleted_at'] != null
              ? DateTime.tryParse(json['deleted_at'])
              : null,
      isOnboarded: json['is_onboarded'] ?? false,
      skills:
          json['skills'] != null
              ? (json['skills'] is List
                  ? List<String>.from(json['skills'])
                  : [json['skills'].toString()])
              : null,
      couponCode: json['coupon_code'],
      tosAccepted: json['tos_accepted'] ?? false,
      countryId: json['country_id']?.toString(),
      stateId: json['state_id']?.toString(),
      cityId: json['city_id']?.toString(),
      zipCode: json['zip_code'],
      streetAddress: json['street_address'],
      checkrCandidateId: json['checkr_candidate_id'],
      stripeAccountId: json['stripe_account_id'],
      isCheckerStatus: json['is_checker_status'] ?? false,
      currentStep: json['current_step'] ?? "personal_info",
      recentAttempts: json['recent_attempts'] ?? 0,
      lastAttemptTime:
          json['last_attempt_time'] != null
              ? DateTime.tryParse(json['last_attempt_time'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'status': status,
      'is_onboarded': isOnboarded,
      'is_checker_status': isCheckerStatus,
      'current_step': currentStep,
      'recent_attempts': recentAttempts,
      'last_attempt_time': lastAttemptTime,
      'skills': skills,
      'coupon_code': couponCode,
      'tos_accepted': tosAccepted,
      'country_id': countryId,
      'state_id': stateId,
      'city_id': cityId,
      'zip_code': zipCode,
      'street_address': streetAddress,
      'checkr_candidate_id': checkrCandidateId,
      'stripe_account_id': stripeAccountId,
      'is_active': isActive,
      'is_online': isOnline,
      'is_verified': isVerified,
      'verified_type': verifiedType,
      'time_zone': timeZone,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'deleted_at': deletedAt,
      'avg_rating': avgRating,
      'total_reviews': totalReviews,
      'stripe_customer_id': stripeCustomerId,
      'role': role,
      'gender': gender,
      'date_of_birth': dateOfBirth,
      'about_me': aboutMe,
      'experience': experience,
      'profile_image_id': profileImageId,
      'background_image_id': backgroundImageId,
      'password_reset_at': passwordResetAt,
    };
  }
}
