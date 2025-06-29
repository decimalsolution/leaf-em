import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/empty-state.dart';
import 'package:leaf_em/widgets/appointment_card_widget.dart';

class CancelledAppointment extends StatefulWidget {
  const CancelledAppointment({super.key});

  @override
  State<CancelledAppointment> createState() => _CancelledAppointmentState();
}

class _CancelledAppointmentState extends State<CancelledAppointment> {
  bool hasCancelledAppointment = true;
  bool isLoading = true;
  String? errorMessage;
  List<Map<String, dynamic>> cancelledAppointments = [];

  @override
  void initState() {
    super.initState();
    _fetchCancelledAppointments();
  }

  Future<void> _fetchCancelledAppointments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    final result = await AppointmentService().fetchAppointments(
      userType: 'plant_parent',
      appointmentSlotStatus: 'cancelled',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      setState(() {
        cancelledAppointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        hasCancelledAppointment = cancelledAppointments.isNotEmpty;
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Failed to fetch appointments';
        isLoading = false;
        hasCancelledAppointment = false;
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
          'Cancelled Appointments',
          style: TextStyle(
            fontSize: 20,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.cream,
          ),
        ),
        centerTitle: true,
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
              : hasCancelledAppointment
              ? ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.01,
                ),
                itemCount: cancelledAppointments.length,
                itemBuilder: (context, index) {
                  final appointment = cancelledAppointments[index];
                  return Column(
                    children: [
                      AppointmentCardWidget(
                        appointment: appointment,
                        statusText: 'CANCELLED',
                        statusColor: AppColors.cream,
                        statusBackgroundColor: AppColors.coral,
                        statusBorderColor: Colors.transparent,
                        primaryButtonText: 'BOOK AGAIN',
                        showChatButton: false,
                        showMoreMenu: false,
                        isPrimaryButtonEnabled: true,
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
                      ),
                      if (index < cancelledAppointments.length - 1)
                        SizedBox(height: screenHeight * 0.01),
                    ],
                  );
                },
              )
              : EmptyState(
                title: "No Appointments Yet",
                subtitle:
                    "Your cancelled appointments will appear here. Start by finding the perfect plant sitter for your green friends!",
                imageAsset: 'assets/images/plant.png',
                buttonText: 'FIND A SITTER',
                buttonIconAsset: 'assets/icons/plant.svg',
                onButtonPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => Bookappointment()),
                  );
                },
                infoText: "Need help? Contact our support team",
                infoIcon: Icons.info_outline,
              ),
    );
  }
}
