import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/sitter-pages/rescheduling-screen.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-overview.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/sitter-pages/sitter-appointment-overview.dart';
import 'package:leaf_em/widgets/appointment_card_widget.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';
import 'package:leaf_em/widgets/empty-state.dart';

class RescheduledAppointments extends StatefulWidget {
  const RescheduledAppointments({super.key});

  @override
  State<RescheduledAppointments> createState() =>
      _RescheduledAppointmentsState();
}

class _RescheduledAppointmentsState extends State<RescheduledAppointments> {
  bool isLoading = true;
  String? errorMessage;
  bool hasRescheduled = true;
  List<Map<String, dynamic>> rescheduledAppointments = [];
  List<CustomPopupMenuController> _controllers = [];

  @override
  void initState() {
    super.initState();
    _fetchRescheduledAppointments();
  }

  Future<void> _fetchRescheduledAppointments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    final result = await AppointmentService().fetchAppointments(
      userType: 'plant_parent',
      appointmentSlotStatus: 'rescheduled',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      setState(() {
        rescheduledAppointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        hasRescheduled = rescheduledAppointments.isNotEmpty;
        isLoading = false;

        // Initialize popup controllers for each appointment
        _controllers = List.generate(
          rescheduledAppointments.length,
          (index) => CustomPopupMenuController(),
        );
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Failed to fetch appointments';
        isLoading = false;
        hasRescheduled = false;
      });
    }
  }

  Widget _buildPopupMenu(String appointmentId, int index) {
    return Container(
      width: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            dense: true,
            leading: Icon(Icons.cancel_outlined, color: Colors.red, size: 20),
            title: Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Outfit-Medium',
                fontSize: 14,
                color: Colors.red,
              ),
            ),
            onTap: () {
              _controllers[index].hideMenu();
              _showCancelDialog(context);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        titleSpacing: -screenWidth * 0.03,
        title: Text(
          'Rescheduled Appointments',
          style: TextStyle(
            fontSize: 20,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.cream,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.cream),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body:
          isLoading
              ? Center(child: CircularProgressIndicator())
              : errorMessage != null
              ? Center(
                child: Text(
                  errorMessage!,
                  style: TextStyle(fontFamily: 'Outfit'),
                ),
              )
              : hasRescheduled
              ? ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.01,
                ),
                itemCount: rescheduledAppointments.length,
                itemBuilder: (context, index) {
                  final appointment = rescheduledAppointments[index];
                  return Column(
                    children: [
                      Builder(
                        builder: (context) {
                          // Check who rescheduled the appointment
                          bool rescheduledByParent =
                              appointment['appointment_slots']['rescheduled_by'] ==
                              'plant_parent';

                          return AppointmentCardWidget(
                            appointment: appointment,
                            statusText: 'RESCHEDULED',
                            statusColor: Colors.blue[700],
                            statusBackgroundColor: Colors.blue[100],
                            statusBorderColor: Colors.transparent,
                            primaryButtonText:
                                rescheduledByParent
                                    ? 'RESCHEDULE'
                                    : 'VIEW DETAILS',
                            secondaryButtonText:
                                rescheduledByParent ? 'VIEW DETAILS' : null,
                            showChatButton: true,
                            showMoreMenu: rescheduledByParent,
                            isPrimaryButtonEnabled: true,
                            moreMenuWidget:
                                rescheduledByParent
                                    ? _buildPopupMenu(
                                      appointment['_id'] ?? '',
                                      index,
                                    )
                                    : null,
                            popupController:
                                rescheduledByParent &&
                                        index < _controllers.length
                                    ? _controllers[index]
                                    : null,
                            onPrimaryButtonPressed: () {
                              if (rescheduledByParent) {
                                // Show reschedule screen if rescheduled by parent
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder:
                                        (context) => ReschedulingScreen(
                                          appointmentId:
                                              appointment['_id'] ?? '',
                                          appointmentDate:
                                              appointment['appointment_start_date'] ??
                                              '',
                                          appointmentStartTime:
                                              appointment['appointment_start_date'] ??
                                              '',
                                          appointmentEndTime:
                                              appointment['appointment_end_date'] ??
                                              '',
                                          userType: 'parent',
                                        ),
                                  ),
                                );
                              } else {
                                // Show appointment details if rescheduled by sitter
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => SitterAppointmentOverview(
                                          appointmentId:
                                              appointment['_id'] ?? '',
                                          userType: 'plant_parent',
                                          showAcceptRejectButtons: false,
                                        ),
                                  ),
                                );
                              }
                            },
                            onSecondaryButtonPressed:
                                rescheduledByParent
                                    ? () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (context) => AppointmentOverview(
                                                appointmentId:
                                                    appointment['_id'] ?? '',
                                              ),
                                        ),
                                      );
                                    }
                                    : null,
                            onChatButtonPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder:
                                      (context) => MainScreen(
                                        userType: '',
                                        initialIndex: 3,
                                      ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                      if (index < rescheduledAppointments.length - 1)
                        SizedBox(height: screenHeight * 0.01),
                    ],
                  );
                },
              )
              : EmptyState(
                title: "No Rescheduled Appointments",
                subtitle:
                    "Your rescheduled appointments will appear here when you reschedule any appointment.",
                imageAsset: 'assets/images/plant.png',
                buttonText: 'VIEW ALL APPOINTMENTS',
                buttonIconAsset: 'assets/icons/calendar-checkmark-icon.svg',
                onButtonPressed: () {
                  Navigator.pop(context);
                },
                infoText: "Need help? Contact our support team",
                infoIcon: Icons.info_outline,
              ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    DateTime appointmentDateTime = DateTime.now().add(
      Duration(days: 2),
    ); // Placeholder, ideally use appointment date
    DateTime now = DateTime.now();
    Duration difference = appointmentDateTime.difference(now);

    String refundPolicy;
    if (difference.inHours >= 48) {
      refundPolicy =
          'Since the appointment is more than 48 hours away, you will receive a 100% refund of service charges (platform fees retained).';
    } else {
      refundPolicy =
          'Since the appointment is less than 48 hours away, you will receive a 50% refund of service charges. Platform fees are retained, and of the retained service charges, 20% will be kept by the platform and 80% will go to the sitter.';
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            'Confirm Cancellation',
            style: TextStyle(fontFamily: 'Unbounded-Bold', fontSize: 20),
          ),
          content: Text(
            refundPolicy,
            style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'No, Keep',
                style: TextStyle(
                  color: AppColors.gray,
                  fontFamily: 'Outfit-Bold',
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryButton,
              ),
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Appointment cancelled successfully.'),
                  ),
                );
                // Optionally navigate to a cancelled screen
              },
              child: Text(
                'Yes, Cancel',
                style: TextStyle(
                  fontFamily: 'Outfit-Bold',
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
