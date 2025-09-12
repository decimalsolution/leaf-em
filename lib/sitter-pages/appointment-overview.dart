import 'dart:developer';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/user_type_bloc.dart';
import 'package:leaf_em/parent-pages/appointment-screens/payment-overviewscreen.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/utils/app_config.dart';
import 'package:leaf_em/utils/appointment_overview_helpers.dart';
import 'package:leaf_em/widgets/appointment/appointment_actions_widget.dart';
import 'package:leaf_em/widgets/appointment/appointment_info_widget.dart';
import 'package:leaf_em/widgets/appointment/appointment_location_widget.dart';
import 'package:leaf_em/widgets/appointment/completed_appointment_actions_widget.dart';
import 'package:leaf_em/widgets/appointment/equipment_used_widget.dart';
import 'package:leaf_em/widgets/appointment/payment_summary_widget.dart';
import 'package:leaf_em/widgets/appointment/recurring_appointments_widget.dart';
import 'package:leaf_em/widgets/appointment/service_photos_widget.dart';
import 'package:leaf_em/widgets/error_state_widget.dart';
import 'package:leaf_em/widgets/awesome_loader.dart';

class AppointmentOverview extends StatefulWidget {
  final String appointmentId;

  const AppointmentOverview({super.key, required this.appointmentId});

  @override
  State<AppointmentOverview> createState() => _AppointmentOverviewState();
}

class _AppointmentOverviewState extends State<AppointmentOverview> {
  // State variables
  bool _isAccepted = false;
  bool _saveChanges = false;
  bool _isEditing = false;
  bool _isAcceptLoading = false;
  bool _isRejectLoading = false;
  double? _serviceFeePercentage;
  List<Map<String, dynamic>>? _negotiations;

  // Appointment data state
  Map<String, dynamic>? _appointmentData;
  List<Map<String, dynamic>>? _localServiceSummaries;
  bool _isLoadingAppointment = true;
  String? _appointmentError;
  List<dynamic>? _checkoutImages;

  List<dynamic> _appointmentPlants = [];

  // Recurring appointments state
  List<Map<String, dynamic>>? _recurringAppointments;
  bool _isLoadingRecurring = false;
  String? _recurringError;

  @override
  void initState() {
    super.initState();
    _refreshAppConfig();
    // We'll initialize the service fee percentage in the build method
    // since we need access to the UserTypeBloc
    _fetchAppointment();
    _fetchNegotiations();
  }

  Future<void> _refreshAppConfig() async {
    try {
      await AppConfig().refresh();
      if (mounted) {
        setState(() {
          // Trigger rebuild to reflect latest config values
        });
      }
    } catch (e) {
      print('Error refreshing app config: $e');
    }
  }

  String _getUserTypeString(bool isPlantSitter) {
    return isPlantSitter ? 'plant_sitter' : 'plant_parent';
  }

  void _initializeServiceFeePercentage(bool isPlantSitter) {
    _serviceFeePercentage ??=
        (isPlantSitter
            ? double.parse(AppConfig().platformFeeForSitter)
            : double.parse(AppConfig().platformFeeForParent)) /
        100;
  }

  Future<void> _fetchAppointment() async {
    setState(() {
      _isLoadingAppointment = true;
      _appointmentError = null;
    });

    try {
      final result = await AppointmentService().fetchAppointmentById(
        widget.appointmentId,
        userType: 'sitter',
      );

      if (result['success'] == true) {
        final data = result['data'];

        log('data: $data');

        // Fetch plants linked to this appointment
        try {
          final plantsResult = await AppointmentService()
              .fetchAppointmentPlants(widget.appointmentId);
          if (plantsResult['success'] == true) {
            _appointmentPlants = plantsResult['data'];
          }
        } catch (e) {
          print('Error fetching appointment plants: $e');
        }

        // Fetch checkout images if appointment is completed
        if (data['summary']?['status'] == 'completed') {
          try {
            final checkoutImagesResult = await AppointmentService()
                .fetchCheckoutImages(widget.appointmentId);
            if (checkoutImagesResult['success'] == true) {
              _checkoutImages = checkoutImagesResult['data'];
            }
          } catch (e) {
            print('Error fetching checkout images: $e');
          }
        }

        setState(() {
          _appointmentData = data;
          // Convert services to local format for editing
          if (data['services'] != null) {
            _localServiceSummaries =
                AppointmentOverviewHelpers.convertServicesToSummaries(
                  data['services'],
                  data['totals'],
                  data['fees'],
                );
          }
          _isLoadingAppointment = false;
        });

        // Check if appointment is recurring and fetch recurring appointments
        final isRecurring = data['isRecurring'] == true;
        final recurringGroupId = data['recurringGroupId']?.toString();

        if (isRecurring &&
            recurringGroupId != null &&
            recurringGroupId.isNotEmpty) {
          await _fetchRecurringAppointments(recurringGroupId);
        }
      } else {
        setState(() {
          _appointmentError = result['message'] ?? 'Unknown error';
          _isLoadingAppointment = false;
        });
      }
    } catch (e) {
      setState(() {
        _appointmentError = e.toString();
        _isLoadingAppointment = false;
      });
    }
  }

  Future<void> _fetchNegotiations() async {
    final result = await AppointmentService().fetchAppointmentNegotiations(
      widget.appointmentId,
    );
    if (result['success'] == true && result['data'] != null) {
      final negotiationsList = result['data'] as List<dynamic>;
      if (negotiationsList.isNotEmpty) {
        final latestNegotiation = negotiationsList.first;
        final negotiations =
            latestNegotiation['data']['apiData']['negotiate_prices']
                as List<dynamic>;
        setState(() {
          _negotiations =
              negotiations.map((e) => Map<String, dynamic>.from(e)).toList();
        });
      }
    }
  }

  Future<void> _fetchRecurringAppointments(String recurringGroupId) async {
    setState(() {
      _isLoadingRecurring = true;
      _recurringError = null;
    });

    try {
      final result = await AppointmentService().fetchRecurringAppointments(
        recurringGroupId,
      );

      if (result['success'] == true) {
        setState(() {
          _recurringAppointments = List<Map<String, dynamic>>.from(
            result['data'] ?? [],
          );
          _isLoadingRecurring = false;
        });
      } else {
        setState(() {
          _recurringError =
              result['message'] ?? 'Failed to fetch recurring appointments';
          _isLoadingRecurring = false;
        });
      }
    } catch (e) {
      setState(() {
        _recurringError = e.toString();
        _isLoadingRecurring = false;
      });
    }
  }

  void _handleServiceUpdate(Map<String, dynamic> service, double newRate) {
    setState(() {
      if (_localServiceSummaries != null) {
        final serviceId = service['label'] ?? service['type'];
        final idx = _localServiceSummaries!.indexWhere(
          (s) =>
              s['type'] == 'services' && (s['label'] ?? s['type']) == serviceId,
        );
        if (idx >= 0) {
          _localServiceSummaries![idx]['value'] = newRate;
        }
        AppointmentOverviewHelpers.recalculateSummary(
          _localServiceSummaries,
          _serviceFeePercentage ?? 0.0,
          _isEditing,
        );
      }
      _saveChanges = true;
    });
  }

  void _toggleEditMode() {
    if (_appointmentData != null && _appointmentData!['services'] != null) {
      setState(() {
        _isEditing = !_isEditing;
      });
    }
  }

  Future<void> _handleAccept(String userType, {bool acceptAll = false}) async {
    setState(() {
      _isAcceptLoading = true;
    });

    try {
      if (userType == 'plant_parent' &&
          _appointmentData?['summary']['status'] == 'negotiated') {
        // Plant parent accepting negotiation
        final result = await AppointmentService().acceptAppointmentNegotiation(
          widget.appointmentId,
        );
        if (result['success'] == true) {
          setState(() {
            _isAccepted = true;
          });
          _showSuccessMessage('Negotiation accepted successfully!');
          Future.delayed(const Duration(milliseconds: 500), () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder:
                    (context) => PaymentOverviewScreen(
                      appointmentId: widget.appointmentId,
                    ),
              ),
            );
          });
        } else {
          _showErrorMessage(
            result['message'] ?? 'Failed to accept negotiation',
          );
        }
      } else {
        // Plant sitter logic
        final originalSummaries =
            AppointmentOverviewHelpers.convertServicesToSummaries(
              _appointmentData?['services'] as List? ?? [],
              _appointmentData?['totals'],
              _appointmentData?['fees'],
            );
        final localSummaries = _localServiceSummaries;
        final eq = const DeepCollectionEquality().equals;
        bool changed = false;
        if (originalSummaries.isNotEmpty && localSummaries != null) {
          changed = !eq(originalSummaries, localSummaries);
        }

        if (changed && _appointmentData?['summary']['status'] == 'requested') {
          // Send negotiate price call
          // Convert summaries for API call (plant parent perspective with positive fees)
          final plantParentFeePercentage = double.parse(
            AppConfig().platformFeeForParent,
          );
          final apiSummaries =
              AppointmentOverviewHelpers.convertSummariesForApiCall(
                localSummaries!,
                plantParentFeePercentage / 100,
              );

          final result = await AppointmentService().negotiateAppointmentPrice(
            widget.appointmentId,
            userType: 'sitter',
            updatedServiceSummaries: apiSummaries,
            acceptAll: acceptAll,
          );
          if (result['success'] == true) {
            setState(() {
              _saveChanges = false;
            });
            _showSuccessMessage('Price negotiation sent to parent!');
            _navigateToPendingAppointments();
          } else {
            _showErrorMessage(result['message'] ?? 'Failed to negotiate price');
          }
          return;
        }

        // If not changed, proceed with normal accept
        final result = await AppointmentService()
            .changeAppointmentApprovalStatus(
              widget.appointmentId,
              newApprovalStatus: 'accepted',
              userType: 'sitter',
              acceptAll: acceptAll,
            );
        if (result['success'] == true) {
          setState(() {
            _isAccepted = true;
          });
          _showSuccessMessage('Appointment accepted successfully!');
          _navigateToPendingAppointments();
        } else {
          _showErrorMessage(
            result['message'] ?? 'Failed to accept appointment',
          );
        }
      }
    } finally {
      setState(() {
        _isAcceptLoading = false;
      });
    }
  }

  Future<void> _handleRejectAppointment({bool rejectAll = false}) async {
    setState(() {
      _isRejectLoading = true;
    });

    try {
      final result = await AppointmentService().cancelAppointment(
        widget.appointmentId,
        userType: 'sitter',
        rejectAll: rejectAll,
      );
      if (result['success'] == true) {
        if (mounted) {
          _showSuccessMessage(
            rejectAll
                ? 'All recurring appointments rejected successfully'
                : 'Appointment rejected successfully',
            backgroundColor: Colors.red,
          );
          _navigateToPendingAppointments();
        }
      } else {
        if (mounted) {
          _showErrorMessage(
            result['message'] ?? 'Failed to reject appointment',
          );
        }
      }
    } finally {
      setState(() {
        _isRejectLoading = false;
      });
    }
  }

  void _showSuccessMessage(String message, {Color? backgroundColor}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor ?? Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _navigateToPendingAppointments() {
    Future.delayed(const Duration(milliseconds: 500), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => MainScreen(initialIndex: 0)),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return BlocBuilder<UserTypeBloc, UserTypeState>(
      builder: (context, userTypeState) {
        final isPlantSitter = userTypeState.isPlantSitter;
        final userType = _getUserTypeString(isPlantSitter);

        // Initialize service fee percentage when we have access to user type
        _initializeServiceFeePercentage(isPlantSitter);

        if (_isLoadingAppointment) {
          return Scaffold(
            backgroundColor: const Color(0xFFFAFAFA),
            body: AwesomeLoader(message: 'Loading appointment details...'),
          );
        }
        if (_appointmentError != null) {
          return Scaffold(
            backgroundColor: const Color(0xFFFAFAFA),
            appBar: AppBar(
              titleSpacing: 0,
              leading: Container(
                margin: const EdgeInsets.only(left: 8),
                child: IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios_new,
                    size: 20,
                    color: AppColors.darkGreen,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              title: Text(
                'Appointment Overview',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Unbounded-Medium',
                  color: AppColors.darkGreen,
                ),
              ),
              backgroundColor: Colors.white,
              elevation: 0,
              shadowColor: Colors.black12,
            ),
            body: ErrorStateWidget(
              title: 'Unable to Load Appointment',
              message: 'We couldn\'t load the appointment details right now.',
              errorDetails: _appointmentError,
              onRetry: _fetchAppointment,
              retryButtonText: 'Try Again',
            ),
          );
        }

        // Use local summaries if available and in edit mode or after save
        final summaries =
            (_localServiceSummaries != null && (_isEditing || _saveChanges))
                ? _localServiceSummaries!
                : AppointmentOverviewHelpers.convertServicesToSummaries(
                  _appointmentData?['services'] as List? ?? [],
                  _appointmentData?['totals'],
                  _appointmentData?['fees'],
                );

        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFA),
          appBar: AppBar(
            titleSpacing: 0,
            leading: Container(
              margin: const EdgeInsets.only(left: 8),
              child: IconButton(
                icon: Icon(
                  Icons.arrow_back_ios_new,
                  size: 20,
                  color: AppColors.darkGreen,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            title: Text(
              'Appointment Overview',
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Unbounded-Medium',
                color: AppColors.darkGreen,
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 0,
            shadowColor: Colors.black12,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(screenWidth * 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Location Section
                  AppointmentLocationWidget(appointmentData: _appointmentData),

                  SizedBox(height: screenHeight * 0.024),

                  // Appointment Information Section
                  AppointmentInfoWidget(
                    appointmentData: _appointmentData,
                    appointmentPlants: _appointmentPlants,
                    userType: userType,
                  ),

                  SizedBox(height: screenHeight * 0.024),

                  // Payment Summary Section
                  PaymentSummaryWidget(
                    summaries: summaries,
                    appointmentData: _appointmentData,
                    negotiations: _negotiations,
                    userType: userType,
                    isEditing: _isEditing,
                    saveChanges: _saveChanges,
                    onEditToggle: _toggleEditMode,
                    onServiceUpdate: _handleServiceUpdate,
                  ),

                  SizedBox(height: screenHeight * 0.024),

                  // Recurring Appointments Timeline Section
                  RecurringAppointmentsWidget(
                    appointmentData: _appointmentData,
                    recurringAppointments: _recurringAppointments,
                    isLoadingRecurring: _isLoadingRecurring,
                    recurringError: _recurringError,
                  ),

                  // Add spacing only if recurring section is shown
                  if (_appointmentData?['isRecurring'] == true)
                    SizedBox(height: screenHeight * 0.024),

                  // Equipment Used Section (only for completed appointments)
                  if (_appointmentData?['summary']?['status'] ==
                      'completed') ...[
                    EquipmentUsedWidget(
                      equipments: _appointmentData?['equipments'] ?? [],
                    ),
                    SizedBox(height: screenHeight * 0.024),
                  ],

                  // Service Photos Section (only for completed appointments with images)
                  if (_appointmentData?['summary']?['status'] == 'completed' &&
                      _checkoutImages != null &&
                      _checkoutImages!.isNotEmpty) ...[
                    ServicePhotosWidget(checkoutImages: _checkoutImages!),
                    SizedBox(height: screenHeight * 0.024),
                  ],

                  // Action Button Section - different for completed vs other statuses
                  if (_appointmentData?['summary']?['status'] == 'completed')
                    CompletedAppointmentActionsWidget(
                      appointmentData: _appointmentData,
                      checkoutImages: _checkoutImages,
                    )
                  else
                    AppointmentActionsWidget(
                      appointmentData: _appointmentData,
                      userType: userType,
                      isAccepted: _isAccepted,
                      saveChanges: _saveChanges,
                      isAcceptLoading: _isAcceptLoading,
                      isRejectLoading: _isRejectLoading,
                      onAccept: () => _handleAccept(userType, acceptAll: false),
                      onAcceptAll:
                          () => _handleAccept(userType, acceptAll: true),
                      onReject:
                          () => _handleRejectAppointment(rejectAll: false),
                      onRejectAll:
                          () => _handleRejectAppointment(rejectAll: true),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
