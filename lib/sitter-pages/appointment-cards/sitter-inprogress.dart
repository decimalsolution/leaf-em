import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/flow-screens/check-out.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/widgets/appointment_card_widget.dart';
import 'package:leaf_em/widgets/empty-state-sitter.dart';

class SitterInProgress extends StatefulWidget {
  const SitterInProgress({super.key});

  @override
  State<SitterInProgress> createState() => _SitterInProgressState();
}

class _SitterInProgressState extends State<SitterInProgress> {
  bool hasInProgressAppointments = true;
  bool isLoading = true;
  String? errorMessage;
  List<Map<String, dynamic>> inProgressAppointments = [];

  @override
  void initState() {
    super.initState();
    _fetchInProgressAppointments();
  }

  Future<void> _fetchInProgressAppointments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    final result = await AppointmentService().fetchAppointments(
      userType: 'plant_sitter',
      appointmentSlotStatus: 'current',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      setState(() {
        inProgressAppointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        hasInProgressAppointments = inProgressAppointments.isNotEmpty;
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Failed to fetch appointments';
        isLoading = false;
        hasInProgressAppointments = false;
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
          'In Progress Appointment',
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
              : hasInProgressAppointments
              ? ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.01,
                ),
                itemCount: inProgressAppointments.length,
                itemBuilder: (context, index) {
                  var appointment = inProgressAppointments[index];
                  final status = appointment['status'] ?? 'In Progress';

                  return AppointmentCardWidget(
                    appointment: appointment,
                    statusText: 'IN PROGRESS',
                    statusColor: AppColors.darkGreen,
                    statusBackgroundColor: Colors.green[200],
                    statusBorderColor: Colors.green[300],
                    primaryButtonText: 'ADD PHOTOS & CHECKOUT',
                    showChatButton: true,
                    showMoreMenu: false,
                    onPrimaryButtonPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => CheckOutScreen(
                                appointmentId: appointment['_id'].toString(),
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
                    "Your in-progress appointments will appear here. You can check out the appointment details and chat with the plant parent to get started!",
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
