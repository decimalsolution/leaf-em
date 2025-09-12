import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/select-payment-method.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/cancelled-appointment.dart';
import 'package:leaf_em/utils/app_config.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';

class CancelAppointmentDialog extends StatefulWidget {
  final String appointmentId;
  final VoidCallback onAppointmentCancelled;

  const CancelAppointmentDialog({
    Key? key,
    required this.appointmentId,
    required this.onAppointmentCancelled,
  }) : super(key: key);

  static Future<void> show({
    required BuildContext context,
    required String appointmentId,
    required VoidCallback onAppointmentCancelled,
  }) {
    return showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.6),
      builder:
          (context) => CancelAppointmentDialog(
            appointmentId: appointmentId,
            onAppointmentCancelled: onAppointmentCancelled,
          ),
    );
  }

  @override
  State<CancelAppointmentDialog> createState() =>
      _CancelAppointmentDialogState();
}

class _CancelAppointmentDialogState extends State<CancelAppointmentDialog> {
  bool isLoading = false;
  String? cancellationReason;
  Map<String, dynamic>? appointmentData;
  bool isLessThanTwoDays = false;

  @override
  void initState() {
    super.initState();
    _refreshAppConfig();
    _fetchAppointmentDetails();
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

  String get _userType {
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      return userState.user.role;
    }
    return 'plant_parent';
  }

  bool _checkIfLessThanTwoDays() {
    if (appointmentData == null ||
        appointmentData!['schedule'] == null ||
        appointmentData!['schedule']['startDate'] == null) {
      return false;
    }

    // Check if appointment is confirmed or rescheduled
    final String appointmentStatus =
        appointmentData!['summary']['status']?.toString().toLowerCase() ?? '';

    final bool isConfirmedOrRescheduled =
        appointmentStatus == 'confirmed' || appointmentStatus == 'rescheduled';

    // Only apply 48-hour rule for confirmed or rescheduled appointments
    if (!isConfirmedOrRescheduled) {
      return false;
    }

    final startDate = DateTime.parse(appointmentData!['schedule']['startDate']);
    final now = DateTime.now();
    final difference = startDate.difference(now);

    return difference.inHours <= (AppConfig().appointmentCancelPeriod);
  }

  Future<void> _fetchAppointmentDetails() async {
    try {
      setState(() {
        isLoading = true;
      });

      final result = await AppointmentService().fetchAppointmentById(
        widget.appointmentId,
        userType: _userType,
      );

      setState(() {
        appointmentData = result['data'];
        isLoading = false;
        isLessThanTwoDays = _checkIfLessThanTwoDays();
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to fetch appointment details: $e')),
        );
      }
    }
  }

  Future<void> _handleCancelAppointment() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    try {
      final result = await AppointmentService().cancelAppointment(
        widget.appointmentId,
        userType: _userType,
        rejectAll: false,
        cancellationReason: cancellationReason,
        isCancellationCall: true,
      );

      if (!mounted) return;

      Navigator.of(context).pop();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result['message'] ?? 'Cancelled')));

      if (result['success'] == true) {
        widget.onAppointmentCancelled();
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (context) => CancelledAppointment()));
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('An error occurred: $e')));
      }
    }
  }

  void _handleKeepAppointment() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    print(appointmentData);

    final timeToStart =
        appointmentData != null
            ? DateTime.parse(
              appointmentData!['schedule']['startDate'],
            ).difference(DateTime.now()).inHours
            : 0;

    return WillPopScope(
      onWillPop: () async => !isLoading,
      child: Stack(
        children: [
          Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(
              horizontal: size.width * 0.08,
              vertical: 24,
            ),
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Container(
                constraints: BoxConstraints(maxHeight: size.height * 0.8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 20,
                      offset: Offset(0, 10),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header with gradient background
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.fromLTRB(24, 32, 24, 20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.coral.withOpacity(0.05),
                              AppColors.coral.withOpacity(0.025),
                            ],
                          ),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(24),
                            topRight: Radius.circular(24),
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.coral.withOpacity(0.2),
                                    AppColors.coral.withOpacity(0.1),
                                  ],
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.coral.withOpacity(0.2),
                                    blurRadius: 15,
                                    offset: Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.cancel_outlined,
                                size: 40,
                                color: AppColors.coral,
                              ),
                            ),
                            SizedBox(height: 20),
                            Text(
                              "Cancel Appointment",
                              style: TextStyle(
                                fontFamily: 'Unbounded-Bold',
                                fontSize: 20,
                                color: AppColors.darkGreen,
                                fontWeight: FontWeight.w700,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),

                      // Content
                      Padding(
                        padding: EdgeInsets.fromLTRB(24, 24, 24, 32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isLessThanTwoDays) ...[
                              Container(
                                padding: EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.coral.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.coral,
                                    width: 1,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      _userType == 'plant_parent'
                                          ? "Warning: This confirmed appointment is scheduled to start in less than $timeToStart hours. If you cancel, you will be charged a cancellation fee of ${AppConfig().appointmentCancelCharges}% of the total amount and the remaining amount will be refunded."
                                          : "Warning: This confirmed appointment is scheduled to start in less than $timeToStart hours. If you cancel,  If you cancel, you will be charged a cancellation fee of ${AppConfig().appointmentCancelCharges}% of the total amount. This will be deducted from your wallet or future appointments earnings",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: 'Outfit-Medium',
                                        fontSize: 12,
                                        color: AppColors.coral,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 24),
                            ],
                            Text(
                              "Are you sure you want to cancel this appointment request? This action cannot be undone.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Outfit-Regular',
                                fontSize: 14,
                                color: AppColors.darkGray,
                                height: 1.5,
                              ),
                            ),
                            SizedBox(height: 24),
                            // Add cancellation reason text field
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.gray.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: TextField(
                                onChanged: (value) {
                                  setState(() {
                                    cancellationReason =
                                        value.trim().isEmpty ? null : value;
                                  });
                                },
                                maxLines: 3,
                                decoration: InputDecoration(
                                  hintText:
                                      'Reason for cancellation (optional)',
                                  hintStyle: TextStyle(
                                    fontFamily: 'Outfit-Regular',
                                    fontSize: 14,
                                    color: Colors.grey[400],
                                  ),
                                  contentPadding: EdgeInsets.all(16),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            SizedBox(height: 32),
                            Column(
                              children: [
                                SizedBox(
                                  width: double.infinity,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          AppColors.coral,
                                          AppColors.coral.withOpacity(0.8),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.coral.withOpacity(
                                            0.3,
                                          ),
                                          blurRadius: 8,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed:
                                          isLoading
                                              ? null
                                              : _handleCancelAppointment,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        padding: EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        elevation: 0,
                                      ),
                                      child: Text(
                                        isLessThanTwoDays
                                            ? "Yes, Pay and Cancel"
                                            : "Yes, Cancel Appointment",
                                        style: TextStyle(
                                          fontFamily: 'Outfit-Bold',
                                          fontSize: 16,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: TextButton(
                                    onPressed:
                                        isLoading
                                            ? null
                                            : _handleKeepAppointment,
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        side: BorderSide(
                                          color:
                                              isLoading
                                                  ? Colors.grey.withOpacity(0.3)
                                                  : AppColors.gray.withOpacity(
                                                    0.3,
                                                  ),
                                          width: 1,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      "Keep Appointment",
                                      style: TextStyle(
                                        fontFamily: 'Outfit-Medium',
                                        fontSize: 16,
                                        color:
                                            isLoading
                                                ? Colors.grey
                                                : AppColors.darkGray,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.coral,
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        "Please wait...",
                        style: TextStyle(
                          fontFamily: 'Outfit-Medium',
                          fontSize: 14,
                          color: AppColors.darkGray,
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
