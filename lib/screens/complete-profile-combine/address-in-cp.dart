import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';
import 'package:leaf_em/models/address_form_data.dart';
import 'package:leaf_em/parent-pages/parentprofile.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/services/auth_service.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/sitter-background.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/widgets/address/base_address_screen.dart';
import 'package:leaf_em/widgets/profile_progress_header.dart';

class AddresstoCompleteProfile extends StatefulWidget {
  final String userType;
  const AddresstoCompleteProfile({super.key, required this.userType});

  @override
  State<AddresstoCompleteProfile> createState() =>
      _AddresstoCompleteProfileState();
}

class _AddresstoCompleteProfileState extends State<AddresstoCompleteProfile> {
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  AddressFormData? _prefillData;

  @override
  void initState() {
    super.initState();
    if (widget.userType != 'Plant Parent') {
      _fetchPrefillData();
    }
  }

  Future<void> _fetchPrefillData() async {
    try {
      final accessToken = _authService.getAccessToken();
      if (accessToken == null) return;

      final dio = _authService.getDio();
      final response = await dio.get(
        '$apiBaseUrl/service-areas/onboarding-service-area',
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );

      if (response.statusCode == 200 && response.data['data'] != null) {
        setState(() {
          _prefillData = AddressFormData.fromJson(response.data['data']);
        });
      }
    } catch (e) {
      print('Error fetching prefill data: $e');
    }
  }

  Future<void> _handleSubmit(AddressFormData formData) async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get the JSON payload
      final payload = formData.toJson();

      // Remove empty entry instructions from payload
      if (payload['special_instructions'] == null ||
          (payload['special_instructions'] as String).trim().isEmpty) {
        payload.remove('special_instructions');
      }

      // First attempt
      var result = await _authService.completeProfile(
        payload,
        widget.userType == 'Plant Parent' ? 'address' : 'service_area',
      );

      // If first attempt fails, try again
      if (!result['success']) {
        result = await _authService.completeProfile(
          payload,
          widget.userType == 'Plant Parent' ? 'address' : 'service_area',
        );
      }

      if (result['success']) {
        await _updateProgress();
        _handleSuccess();
      } else {
        _showErrorMessage(result['message'] ?? 'Address update failed');
      }
    } catch (e) {
      // If first attempt throws exception, try again
      try {
        final payload = formData.toJson();
        if (payload['special_instructions'] == null ||
            (payload['special_instructions'] as String).trim().isEmpty) {
          payload.remove('special_instructions');
        }

        final result = await _authService.completeProfile(
          payload,
          widget.userType == 'Plant Parent' ? 'address' : 'service_area',
        );

        if (result['success']) {
          await _updateProgress();
          _handleSuccess();
        } else {
          _showErrorMessage(result['message'] ?? 'Address update failed');
        }
      } catch (retryError) {
        _showErrorMessage('Failed to save address: ${e.toString()}');
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateProgress() async {
    final setupProgress = await _authService.fetchSetupProgress();
    if (setupProgress['success'] == true && setupProgress['data'] != null) {
      final steps = context.read<SetupProgressCubit>().state;
      steps.add(widget.userType == 'Plant Parent' ? 'address' : 'service_area');
      if (mounted) {
        context.read<SetupProgressCubit>().setCompletedSteps(steps);
      }
    }
  }

  void _handleSuccess() {
    if (widget.userType == 'Plant Parent') {
      _showSuccessDialog();
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SitterBackground(userType: widget.userType),
        ),
      );
    }
  }

  void _showSuccessDialog() {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          contentPadding: EdgeInsets.all(screenWidth * 0.05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
          ),
          backgroundColor: Colors.white,
          content: SizedBox(
            width: screenWidth * 0.8,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: screenWidth * 0.135,
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  "Success",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontFamily: 'Unbounded-Medium',
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  "You've Completed Your Profile Successfully!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontFamily: 'Outfit-Regular',
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                SizedBox(
                  width: screenWidth * 0.3,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => MainScreen(initialIndex: 0),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryButton,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.1,
                        vertical: screenHeight * 0.015,
                      ),
                    ),
                    child: Text(
                      'OK',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontFamily: 'Outfit-Regular',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: Size.fromHeight(140),
      child: SafeArea(
        child: ProfileProgressHeader(
          onBack: () {
            Navigator.of(context).pop();
          },
          userType: widget.userType,
          currentStep: 2,
          totalSteps: widget.userType == 'Plant Parent' ? 2 : 5,
          stepTitle:
              widget.userType == 'Plant Parent'
                  ? 'Add Parent Address'
                  : 'Add Sitter Address',
          onProfileTap: () {
            widget.userType == 'Plant Parent'
                ? Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder:
                        (context) => Parentprofile(
                          isLimitedView: true,
                          allowBackNavigation: true,
                        ),
                  ),
                )
                : Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder:
                        (context) => SitterProfile(
                          isLimitedView: true,
                          allowBackNavigation: true,
                        ),
                  ),
                );
          },
          onSkip: () {
            widget.userType == 'Plant Parent'
                ? Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => MainScreen(initialIndex: 0),
                  ),
                )
                : Navigator.of(context).push(
                  MaterialPageRoute(
                    builder:
                        (context) =>
                            SitterBackground(userType: widget.userType),
                  ),
                );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Determine configuration based on user type
    final config =
        widget.userType == 'Plant Parent'
            ? AddressFormConfig(
              showApartmentField: true,
              showEntryInstructions: true,
              showRadiusSlider: false,
              showFullAddressSearch: false, // Disable full address editing
              addressNameLabel: 'Location Name',
              addressNamePlaceholder: 'Enter Location (Home/Office)',
              requiredFields: [
                'addressName',
                'street1',
                'city',
                'state',
                'zipCode',
              ],
            )
            : AddressFormConfig(
              showApartmentField: false,
              showEntryInstructions: false,
              showRadiusSlider: true,
              showFullAddressSearch: false, // Disable full address editing
              addressNameLabel: 'Service Area Name',
              addressNamePlaceholder: 'Enter service area name',
              requiredFields: [
                'addressName',
                'street1',
                'city',
                'state',
                'zipCode',
              ],
            );

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          BaseAddressScreen(
            config: config,
            initialData: _prefillData,
            onSubmit: _handleSubmit,
            title:
                widget.userType == 'Plant Parent'
                    ? 'Add Parent Address'
                    : 'Add Sitter Address',
            subtitle:
                widget.userType == 'Plant Parent'
                    ? 'Configure your home address details'
                    : 'Configure your service location and coverage area',
            submitButtonText: 'SUBMIT',
            startWithLocationSearch: true,
          ),
          // Loading overlay during submission
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: Center(
                child: Container(
                  padding: EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.mediumGreen.withOpacity(0.2),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.mediumGreen,
                        ),
                        strokeWidth: 3,
                      ),
                      SizedBox(height: 20),
                      Text(
                        widget.userType == 'Plant Parent'
                            ? 'Saving address...'
                            : 'Saving service area...',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                          color: AppColors.darkGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
