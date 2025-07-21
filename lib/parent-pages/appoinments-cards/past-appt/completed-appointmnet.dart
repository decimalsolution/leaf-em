import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/tip-sitter.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/widgets/appointment_popup_menus.dart';
import 'package:leaf_em/parent-pages/appointment-screens/book_appointment.dart';
import 'package:leaf_em/screens/write-review.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';
import 'package:leaf_em/services/book_again_service.dart';
import 'package:leaf_em/utils/service-selection-state.dart';

class CompletedAppointmnet extends StatefulWidget {
  const CompletedAppointmnet({super.key});

  @override
  State<CompletedAppointmnet> createState() => _CompletedAppointmnetState();
}

class _CompletedAppointmnetState extends State<CompletedAppointmnet> {
  List<CustomPopupMenuController> _controllers = [];
  Key _appointmentListKey = UniqueKey();

  @override
  Widget build(BuildContext context) {
    return AppointmentListScreen(
      key: _appointmentListKey,
      config: AppointmentListConfig(
        title: 'Completed Appointment',
        userType: 'plant_parent',
        appointmentSlotStatus: 'completed',
        primaryButtonText: 'Review & Tip',
        secondaryButtonText: 'Book Again',
        showChatButton: false,
        showMoreMenu: true,
        onPrimaryButtonPressed: (appointment) {
          print("appointment has_reviewed ${appointment['has_reviewed']}");
          print("appointment has_tipped ${appointment['has_tipped']}");
          final hasReviewed = appointment['has_reviewed'];
          final hasTipped = appointment['has_tipped'];
          if (hasReviewed == true && hasTipped == true) {
            showDialog(
              context: context,
              barrierColor: Colors.black.withOpacity(0.6),
              builder:
                  (context) => Dialog(
                    backgroundColor: Colors.transparent,
                    insetPadding: EdgeInsets.all(20),
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.85,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 24,
                            offset: Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Header section
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.fromLTRB(24, 32, 24, 20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.lightGreen.withOpacity(0.1),
                                  AppColors.lightGreen.withOpacity(0.05),
                                ],
                              ),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(24),
                                topRight: Radius.circular(24),
                              ),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppColors.lightGreen.withOpacity(0.2),
                                        AppColors.lightGreen.withOpacity(0.1),
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.lightGreen.withOpacity(
                                          0.2,
                                        ),
                                        blurRadius: 15,
                                        offset: Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 40,
                                    color: AppColors.lightGreen,
                                  ),
                                ),
                                SizedBox(height: 20),
                                Text(
                                  "Already Completed",
                                  style: TextStyle(
                                    fontFamily: 'Unbounded-Bold',
                                    fontSize: 20,
                                    color: AppColors.darkGreen,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),

                          // Content section
                          Padding(
                            padding: EdgeInsets.fromLTRB(24, 0, 24, 24),
                            child: Column(
                              children: [
                                Text(
                                  "You have already reviewed and tipped this appointment. Thank you for completing your feedback!",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Outfit-Regular',
                                    fontSize: 16,
                                    color: AppColors.darkGray,
                                    height: 1.5,
                                  ),
                                ),
                                SizedBox(height: 24),

                                // Button
                                SizedBox(
                                  width: double.infinity,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          AppColors.primaryButton,
                                          AppColors.primaryButton.withOpacity(
                                            0.8,
                                          ),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.primaryButton
                                              .withOpacity(0.3),
                                          blurRadius: 8,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed: () => Navigator.pop(context),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        padding: EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        elevation: 0,
                                      ),
                                      child: Text(
                                        "GOT IT",
                                        style: TextStyle(
                                          fontFamily: 'Outfit-Bold',
                                          fontSize: 16,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            );
          } else if (hasReviewed == true && hasTipped == false) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (_) => TipScreen(
                      appointmentId: appointment['_id'].toString(),
                      sitterName:
                          '${appointment['plant_sitter']['first_name']} ${appointment['plant_sitter']['last_name']}',
                    ),
              ),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (_) => WriteReviewScreen(
                      appointmentId: appointment['_id'].toString(),
                      revieweeId: appointment['plant_sitter']['_id'].toString(),
                      revieweeName:
                          '${appointment['plant_sitter']['first_name']} ${appointment['plant_sitter']['last_name']}',
                    ),
              ),
            );
          }
        },

        onSecondaryButtonPressed: (appointment) async {
          final appointmentId = appointment['_id'] ?? appointment['id'];
          final bookAgainService = BookAgainService();
          final result = await bookAgainService.bookAgainFromAppointmentId(
            appointmentId,
            userType: 'plant_parent',
          );
          if (result['success'] == true) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => Bookappointment(
                      sitterId: ServiceSelectionState().sitterId,
                    ),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  result['message'] ?? 'Failed to fetch appointment data',
                ),
              ),
            );
          }
        },

        // Custom popup menu builder for completed appointments
        moreMenuBuilder: (appointmentId, index, controllers, appointment) {
          return AppointmentPopupMenus.buildCompletedAppointmentMenu(
            context: context,
            appointmentId: appointmentId,
            controller: controllers[index],
          );
        },

        emptyStateConfig: EmptyStateConfig(
          title: "No Appointments Yet",
          subtitle:
              "Your completed appointments will appear here. Start by finding the perfect plant sitter for your green friends!",
          imageAsset: 'assets/images/plant.png',
          buttonText: 'FIND A SITTER',
          buttonIconAsset: 'assets/icons/plant.svg',
          onButtonPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => Bookappointment()),
            );
          },
          infoText: "Need help? Contact our support team",
          infoIcon: Icons.info_outline,
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Clean up popup menu controllers
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }
}
