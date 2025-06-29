import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/widgets/empty-state-sitter.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/appointment_card_widget.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';
import 'package:leaf_em/screens/main-navigation.dart';

class SitterRefundedAppointment extends StatefulWidget {
  const SitterRefundedAppointment({super.key});

  @override
  State<SitterRefundedAppointment> createState() =>
      _SitterRefundedAppointmentState();
}

class _SitterRefundedAppointmentState extends State<SitterRefundedAppointment> {
  bool hasRefundedAppointments = true;
  bool isLoading = true;
  String? errorMessage;
  List<Map<String, dynamic>> refundedAppointments = [];

  @override
  void initState() {
    super.initState();
    _fetchRefundedAppointments();
  }

  Future<void> _fetchRefundedAppointments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    final result = await AppointmentService().fetchAppointments(
      userType: 'plant_sitter',
      appointmentSlotStatus: 'refunded',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      setState(() {
        refundedAppointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        hasRefundedAppointments = refundedAppointments.isNotEmpty;
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Failed to fetch appointments';
        isLoading = false;
        hasRefundedAppointments = false;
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
          'Refunded Appointment',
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
              : hasRefundedAppointments
              ? ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.01,
                ),
                itemCount: refundedAppointments.length,
                itemBuilder: (context, index) {
                  final appointment = refundedAppointments[index];
                  final status = appointment['status'] ?? 'refunded';

                  // Create a modified appointment object for the card widget
                  // Since the sitter version shows plant_parent info, we need to structure it properly
                  Map<String, dynamic> cardAppointment = Map.from(appointment);
                  if (appointment['plant_parent'] != null) {
                    cardAppointment['plant_sitter'] =
                        appointment['plant_parent'];
                  }

                  return AppointmentCardWidget(
                    appointment: cardAppointment,
                    statusText: status.toString().toUpperCase(),
                    statusColor: Colors.red,
                    statusBackgroundColor: Colors.red[100],
                    statusBorderColor: Colors.red[300],
                    primaryButtonText: 'BOOK AGAIN',
                    showPrimaryButton: false,
                    showChatButton: false,
                    showMoreMenu: false,
                    isPrimaryButtonEnabled: true,
                    onPrimaryButtonPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return Bookappointment(
                              sitterId: appointment['plant_sitter_id'],
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              )
              : EmptyStateSitter(
                title: "No Appointments Yet",
                subtitle:
                    "Your refunded appointments will appear here. Start by finding the perfect plant parent to help!",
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
