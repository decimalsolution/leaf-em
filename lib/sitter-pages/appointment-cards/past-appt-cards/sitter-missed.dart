import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/empty-state.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/widgets/empty-state-sitter.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';
import 'package:leaf_em/widgets/appointment_card_widget.dart';

class SitterMissedAppointment extends StatefulWidget {
  const SitterMissedAppointment({super.key});

  @override
  State<SitterMissedAppointment> createState() =>
      _SitterMissedAppointmentState();
}

class _SitterMissedAppointmentState extends State<SitterMissedAppointment> {
  bool hasMissedAppointments = true;
  bool isLoading = true;
  String? errorMessage;
  List<Map<String, dynamic>> missedAppointments = [];

  @override
  void initState() {
    super.initState();
    _fetchMissedAppointments();
  }

  Future<void> _fetchMissedAppointments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    final result = await AppointmentService().fetchAppointments(
      userType: 'plant_sitter',
      appointmentSlotStatus: 'missed',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      setState(() {
        missedAppointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        hasMissedAppointments = missedAppointments.isNotEmpty;
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Failed to fetch appointments';
        isLoading = false;
        hasMissedAppointments = false;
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
        title: Text(
          'Missed Appointment',
          style: TextStyle(
            fontSize: 20,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.cream,
          ),
        ),
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontFamily: 'Unbounded-Bold',
          color: AppColors.cream,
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
              : hasMissedAppointments
              ? ListView.builder(
                padding: EdgeInsets.all(screenWidth * 0.03),
                itemCount: missedAppointments.length,
                itemBuilder: (context, index) {
                  var appointment = missedAppointments[index];

                  return AppointmentCardWidget(
                    appointment: appointment,
                    statusText: 'MISSED',
                    statusColor: AppColors.coral,
                    statusBackgroundColor: AppColors.coral.withOpacity(0.1),
                    showPrimaryButton: false,
                    primaryButtonText: 'BOOK AGAIN',
                    showChatButton: false,
                    onPrimaryButtonPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => Bookappointment(
                                sitterId: appointment['plant_sitter_id'],
                              ),
                        ),
                      );
                    },
                  );
                },
              )
              : EmptyStateSitter(
                title: "No Appointments Yet",
                subtitle:
                    "Your missed appointments will appear here. Start by finding the perfect plant parent to help!",
                imageAsset: 'assets/images/plant.png',
                buttonText: 'FIND A PLANT PARENT',
                onButtonPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => Bookappointment()),
                  );
                },
                buttonIconAsset: null,
                infoText: "Need help? Contact our support team",
                infoIcon: Icons.info_outline,
              ),
    );
  }
}
