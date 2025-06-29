import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/empty-state.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/widgets/appointment_card_widget.dart';

class RefundedAppointments extends StatefulWidget {
  const RefundedAppointments({super.key});

  @override
  State<RefundedAppointments> createState() => _RefundedAppointmentsState();
}

class _RefundedAppointmentsState extends State<RefundedAppointments> {
  bool hasRefundedAppointment = true;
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
      userType: 'plant_parent',
      appointmentSlotStatus: 'refunded',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      setState(() {
        refundedAppointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        hasRefundedAppointment = refundedAppointments.isNotEmpty;
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Failed to fetch appointments';
        isLoading = false;
        hasRefundedAppointment = false;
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
              : hasRefundedAppointment
              ? ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.01,
                ),
                itemCount: refundedAppointments.length,
                itemBuilder: (context, index) {
                  final appointment = refundedAppointments[index];
                  return Column(
                    children: [
                      AppointmentCardWidget(
                        appointment: appointment,
                        statusText: 'REFUNDED',
                        statusColor: AppColors.darkGreen,
                        statusBackgroundColor: Colors.green[100],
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
                      if (index < refundedAppointments.length - 1)
                        SizedBox(height: screenHeight * 0.01),
                    ],
                  );
                },
              )
              : EmptyState(
                title: "No Appointments Yet",
                subtitle:
                    "Your refunded appointments will appear here. Start by finding the perfect plant sitter for your green friends!",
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
