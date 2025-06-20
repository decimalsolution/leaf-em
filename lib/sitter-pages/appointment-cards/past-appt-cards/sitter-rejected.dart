import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/widgets/empty-state-sitter.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/widgets/appointment_card_widget.dart';

class SitterRejectedAppointment extends StatefulWidget {
  const SitterRejectedAppointment({super.key});

  @override
  State<SitterRejectedAppointment> createState() =>
      _SitterRejectedAppointmentState();
}

class _SitterRejectedAppointmentState extends State<SitterRejectedAppointment> {
  bool hasRejectedAppointments = true;
  bool isLoading = true;
  String? errorMessage;
  List<Map<String, dynamic>> rejectedAppointments = [];

  @override
  void initState() {
    super.initState();
    _fetchRejectedAppointments();
  }

  Future<void> _fetchRejectedAppointments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    final result = await AppointmentService().fetchAppointments(
      userType: 'plant_sitter',
      appointmentSlotStatus: 'rejected',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      setState(() {
        rejectedAppointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        hasRejectedAppointments = rejectedAppointments.isNotEmpty;
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Failed to fetch appointments';
        isLoading = false;
        hasRejectedAppointments = false;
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
          'Rejected Appointment',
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
              : hasRejectedAppointments
              ? ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.01,
                ),
                itemCount: rejectedAppointments.length,
                itemBuilder: (context, index) {
                  final appointment = rejectedAppointments[index];
                  return Column(
                    children: [
                      AppointmentCardWidget(
                        appointment: appointment,
                        statusText: 'REJECTED',
                        statusColor: Colors.orange,
                        statusBackgroundColor: Colors.orange[100],
                        statusBorderColor: Colors.transparent,
                        primaryButtonText: '',
                        showPrimaryButton: false,
                        showChatButton: false,
                        showMoreMenu: false,
                        isPrimaryButtonEnabled: false,
                        onPrimaryButtonPressed: null,
                      ),
                      if (index < rejectedAppointments.length - 1)
                        SizedBox(height: screenHeight * 0.01),
                    ],
                  );
                },
              )
              : EmptyStateSitter(
                title: "No Appointments Yet",
                subtitle:
                    "Your rejected appointments will appear here. Start by finding the perfect plant parent to help!",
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
