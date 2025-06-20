import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-rejected.dart';
import 'package:leaf_em/sitter-pages/sitter-appointment-overview.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/empty-state-sitter.dart';
import 'package:leaf_em/widgets/appointment_card_widget.dart';

class SitterRequestedAppointment extends StatefulWidget {
  const SitterRequestedAppointment({super.key});

  @override
  State<SitterRequestedAppointment> createState() =>
      _SitterRequestedAppointmentState();
}

class _SitterRequestedAppointmentState
    extends State<SitterRequestedAppointment> {
  bool hasRequestedAppointment = true;
  bool isLoading = true;
  String? errorMessage;
  List<Map<String, dynamic>> requestedAppointments = [];

  @override
  void initState() {
    super.initState();
    _fetchAppointments();
  }

  Future<void> _fetchAppointments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    final result = await AppointmentService().fetchAppointments(
      userType: 'plant_sitter',
      appointmentSlotStatus: 'requested',
      appointmentApprovalStatus: 'pending',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      print("result: ${result['data']}");
      setState(() {
        requestedAppointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        hasRequestedAppointment = requestedAppointments.isNotEmpty;
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Failed to fetch appointments';
        isLoading = false;
        hasRequestedAppointment = false;
      });
    }
  }

  void _showRejectConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Confirm Rejection',
            style: TextStyle(
              fontFamily: 'Unbounded-Medium',
              fontSize: 18,
              color: AppColors.mediumGreen,
            ),
          ),
          content: Text(
            'Are you sure you want to reject this appointment?',
            style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'CANCEL',
                style: TextStyle(
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => SitterRejectedAppointment(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryButton,
              ),
              child: Text(
                'REJECT',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ),
          ],
        );
      },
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
          'Requested Appointment',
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
              : hasRequestedAppointment
              ? ListView.builder(
                padding: EdgeInsets.all(screenWidth * 0.03),
                itemCount: requestedAppointments.length,
                itemBuilder: (context, index) {
                  var appointment = requestedAppointments[index];

                  return AppointmentCardWidget(
                    appointment: appointment,
                    statusText: 'PENDING',
                    statusColor: AppColors.coral,
                    statusBackgroundColor: Colors.orange[100],
                    primaryButtonText: 'VIEW DETAILS',
                    showChatButton: true,
                    onPrimaryButtonPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder:
                              (context) => SitterAppointmentOverview(
                                appointmentId: appointment['_id'],
                                showAcceptRejectButtons: true,
                                userType: 'plant_sitter',
                              ),
                        ),
                      );
                    },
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
              )
              : EmptyStateSitter(
                title: "No Appointments Yet",
                subtitle:
                    "Your upcoming appointments will appear here. Start by finding the perfect plant parent to help!",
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
