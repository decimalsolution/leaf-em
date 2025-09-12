import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/models/user.dart';
import 'user_event.dart';
import 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  UserBloc() : super(UserInitial()) {
    on<SetUser>((event, emit) {
      emit(UserLoaded(event.user));
    });
    on<ClearUser>((event, emit) {
      emit(UserLoggedOut());
    });
  }

  void updatePartial(Map<String, dynamic> updates) {
    if (state is UserLoaded) {
      final currentUser = (state as UserLoaded).user;
      final updatedUser = User(
        id: updates['id'] ?? currentUser.id,
        firstName: updates['firstName'] ?? currentUser.firstName,
        lastName: updates['lastName'] ?? currentUser.lastName,
        email: updates['email'] ?? currentUser.email,
        emailVerifiedAt:
            updates['emailVerifiedAt'] ?? currentUser.emailVerifiedAt,
        phoneNumber: updates['phoneNumber'] ?? currentUser.phoneNumber,
        password: updates['password'] ?? currentUser.password,
        avgRating: updates['avgRating'] ?? currentUser.avgRating,
        totalReviews: updates['totalReviews'] ?? currentUser.totalReviews,
        stripeCustomerId:
            updates['stripeCustomerId'] ?? currentUser.stripeCustomerId,
        role: updates['role'] ?? currentUser.role,
        status: updates['status'] ?? currentUser.status,
        gender: updates['gender'] ?? currentUser.gender,
        dateOfBirth: updates['dateOfBirth'] ?? currentUser.dateOfBirth,
        aboutMe: updates['aboutMe'] ?? currentUser.aboutMe,
        experience: updates['experience'] ?? currentUser.experience,
        profileImageId: updates['profileImageId'] ?? currentUser.profileImageId,
        backgroundImageId:
            updates['backgroundImageId'] ?? currentUser.backgroundImageId,
        passwordResetAt:
            updates['passwordResetAt'] ?? currentUser.passwordResetAt,
        isActive: updates['isActive'] ?? currentUser.isActive,
        isOnline: updates['isOnline'] ?? currentUser.isOnline,
        isVerified: updates['isVerified'] ?? currentUser.isVerified,
        verifiedType: updates['verifiedType'] ?? currentUser.verifiedType,
        timeZone: updates['timeZone'] ?? currentUser.timeZone,
        createdAt: updates['createdAt'] ?? currentUser.createdAt,
        updatedAt: updates['updatedAt'] ?? currentUser.updatedAt,
        deletedAt: updates['deletedAt'] ?? currentUser.deletedAt,
        isOnboarded: updates['isOnboarded'] ?? currentUser.isOnboarded,
        skills: updates['skills'] ?? currentUser.skills,
        couponCode: updates['couponCode'] ?? currentUser.couponCode,
        tosAccepted: updates['tosAccepted'] ?? currentUser.tosAccepted,
        countryId: updates['countryId'] ?? currentUser.countryId,
        stateId: updates['stateId'] ?? currentUser.stateId,
        cityId: updates['cityId'] ?? currentUser.cityId,
        zipCode: updates['zipCode'] ?? currentUser.zipCode,
        streetAddress: updates['streetAddress'] ?? currentUser.streetAddress,
        checkrCandidateId:
            updates['checkrCandidateId'] ?? currentUser.checkrCandidateId,
        stripeAccountId:
            updates['stripeAccountId'] ?? currentUser.stripeAccountId,
        isCheckerStatus:
            updates['isCheckerStatus'] ?? currentUser.isCheckerStatus,
        currentStep: updates['currentStep'] ?? currentUser.currentStep,
        recentAttempts: updates['recentAttempts'] ?? currentUser.recentAttempts,
        lastAttemptTime:
            updates['lastAttemptTime'] ?? currentUser.lastAttemptTime,
      );
      add(SetUser(updatedUser));
    }
  }
}
