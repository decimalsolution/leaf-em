import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/dispute.dart';
import 'package:leaf_em/screens/write-parent-review.dart';
import 'package:leaf_em/screens/completed-appointment%20overview.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/widgets/empty-state-sitter.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/appointment_card_widget.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';

class SitterCompletedAppointment extends StatefulWidget {
  const SitterCompletedAppointment({super.key});

  @override
  State<SitterCompletedAppointment> createState() =>
      _SitterCompletedAppointmentState();
}

class _SitterCompletedAppointmentState
    extends State<SitterCompletedAppointment> {
  bool isLoading = true;
  String? errorMessage;
  bool isCompleted = true;
  List<Map<String, dynamic>> completedAppointments = [];

  @override
  void initState() {
    super.initState();
    _fetchCompletedAppointments();
  }

  Future<void> _fetchCompletedAppointments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    final result = await AppointmentService().fetchAppointments(
      userType: 'plant_sitter',
      appointmentSlotStatus: 'completed',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      setState(() {
        completedAppointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        isCompleted = completedAppointments.isNotEmpty;
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Failed to fetch appointments';
        isLoading = false;
        isCompleted = false;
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
          'Completed Appointment',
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
              : isCompleted
              ? ListView.builder(
                padding: EdgeInsets.all(screenWidth * 0.03),
                itemCount: completedAppointments.length,
                itemBuilder: (context, index) {
                  final appointment = completedAppointments[index];
                  final status = appointment['status'] ?? 'completed';
                  final popupController = CustomPopupMenuController();

                  return AppointmentCardWidget(
                    appointment: appointment,
                    statusText: status == 'completed' ? 'COMPLETED' : '',
                    statusColor: AppColors.darkGreen,
                    statusBackgroundColor: Colors.green[100],
                    statusBorderColor: Colors.transparent,
                    primaryButtonText: 'WRITE REVIEW',
                    secondaryButtonText: 'VIEW DETAILS',
                    showChatButton: false,
                    showMoreMenu: true,
                    popupController: popupController,
                    moreMenuWidget: Container(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      width: 230,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: () {
                              popupController.hideMenu();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => DisputeScreen(
                                        appointmentId: appointment['_id'],
                                      ),
                                ),
                              );
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.report_problem_outlined, size: 18),
                                  SizedBox(width: 12),
                                  Text(
                                    'Dispute',
                                    style: TextStyle(
                                      fontFamily: 'Outfit',
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Divider(height: 1),
                          InkWell(
                            onTap: () {
                              popupController.hideMenu();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => CompletedAppointmentOverview(
                                        appointmentId: appointment['_id'],
                                        userType: 'plant_sitter',
                                      ),
                                ),
                              );
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.visibility_outlined, size: 18),
                                  SizedBox(width: 12),
                                  Text(
                                    'View Details',
                                    style: TextStyle(
                                      fontFamily: 'Outfit',
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    onPrimaryButtonPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => WriteParentReviewScreen(
                                appointmentId: appointment['_id'],
                                revieweeId: appointment['plant_parent']['_id'],
                                revieweeName:
                                    '${appointment['plant_parent']['first_name']} ${appointment['plant_parent']['last_name']}',
                              ),
                        ),
                      );
                    },
                    onSecondaryButtonPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => CompletedAppointmentOverview(
                                appointmentId: appointment['_id'],
                                userType: 'plant_sitter',
                              ),
                        ),
                      );
                    },
                  );
                },
              )
              : EmptyStateSitter(
                title: "No Completed Appointments",
                subtitle:
                    "Your completed appointments will appear here. Start by finding the perfect plant parent to help!",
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
