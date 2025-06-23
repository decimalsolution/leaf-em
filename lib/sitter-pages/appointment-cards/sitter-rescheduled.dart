import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-cancelled.dart';
import 'package:leaf_em/sitter-pages/sitter-appointment-overview.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/empty-state-sitter.dart';
import 'package:leaf_em/widgets/appointment_card_widget.dart';
import 'package:intl/intl.dart';

class SitterRescheduledAppointments extends StatefulWidget {
  const SitterRescheduledAppointments({super.key});

  @override
  State<SitterRescheduledAppointments> createState() =>
      _SitterRescheduledAppointmentsState();
}

class _SitterRescheduledAppointmentsState
    extends State<SitterRescheduledAppointments> {
  bool hasRescheduledAppointments = true;
  bool isLoading = true;
  String? errorMessage;
  List<Map<String, dynamic>> rescheduledAppointments = [];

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
      userType: 'plant_sitter',
      appointmentSlotStatus: 'rescheduled',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      print(data);
      setState(() {
        rescheduledAppointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        hasRescheduledAppointments = rescheduledAppointments.isNotEmpty;
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Failed to fetch appointments';
        isLoading = false;
        hasRescheduledAppointments = false;
      });
    }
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
              : hasRescheduledAppointments
              ? ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.01,
                ),
                itemCount: rescheduledAppointments.length,
                itemBuilder: (context, index) {
                  var appointment = rescheduledAppointments[index];

                  // Create a modified appointment object for the card widget
                  // Since the sitter version shows plant_parent info, we need to structure it properly
                  Map<String, dynamic> cardAppointment = Map.from(appointment);
                  if (appointment['plant_parent'] != null) {
                    cardAppointment['plant_sitter'] =
                        appointment['plant_parent'];
                  }

                  return Builder(
                    builder: (context) {
                      // Check who rescheduled the appointment
                      bool rescheduledBySitter =
                          appointment['appointment_slots']['rescheduled_by'] ==
                          'plant_sitter';

                      return AppointmentCardWidget(
                        appointment: cardAppointment,
                        statusText: 'RESCHEDULED',
                        statusColor: Colors.blue[700],
                        statusBackgroundColor: Colors.blue[100],
                        statusBorderColor: Colors.blue[300],
                        primaryButtonText:
                            rescheduledBySitter ? 'RESCHEDULE' : 'VIEW DETAILS',
                        secondaryButtonText:
                            rescheduledBySitter ? 'VIEW DETAILS' : null,
                        showChatButton: true,
                        showMoreMenu: false,
                        isPrimaryButtonEnabled: true,
                        onPrimaryButtonPressed: () {
                          if (rescheduledBySitter) {
                            // Show reschedule screen if rescheduled by sitter
                            // Note: You may need to create a sitter version of ReschedulingScreen
                            // For now, navigating to appointment overview
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder:
                                    (context) => SitterAppointmentOverview(
                                      showAcceptRejectButtons: true,
                                      appointmentId: appointment['_id'],
                                      userType: 'plant_sitter',
                                    ),
                              ),
                            );
                          } else {
                            // Show appointment details if rescheduled by parent
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder:
                                    (context) => SitterAppointmentOverview(
                                      showAcceptRejectButtons: true,
                                      appointmentId: appointment['_id'],
                                      userType: 'plant_sitter',
                                    ),
                              ),
                            );
                          }
                        },
                        onSecondaryButtonPressed:
                            rescheduledBySitter
                                ? () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (context) =>
                                              SitterAppointmentOverview(
                                                showAcceptRejectButtons: true,
                                                appointmentId:
                                                    appointment['_id'],
                                                userType: 'plant_sitter',
                                              ),
                                    ),
                                  );
                                }
                                : null,
                        onChatButtonPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (context) =>
                                      MainScreen(userType: '', initialIndex: 3),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              )
              : EmptyStateSitter(
                title: "No Rescheduled Appointments",
                subtitle:
                    "Your rescheduled appointments will appear here. Start by finding the perfect plant parent to help!",
                imageAsset: 'assets/images/plant.png',
                buttonText: 'FIND A PARENT',
                buttonIconAsset: 'assets/icons/plant.svg',
                onButtonPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder:
                          (context) =>
                              MainScreen(userType: 'sitter', initialIndex: 0),
                    ),
                  );
                },
                infoText: "Need help? Contact our support team",
                infoIcon: Icons.info_outline,
              ),
    );
  }
}
