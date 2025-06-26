import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/cancelled-appointment.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-overview.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';
import 'package:leaf_em/screens/chats/chatscreen.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/sitter-pages/rescheduling-screen.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/widgets/empty-state.dart';
import 'package:leaf_em/widgets/appointment_card_widget.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';
import 'package:leaf_em/widgets/reschedule_appointment_modal.dart';

// ignore: must_be_immutable
class ConfirmedAppointments extends StatefulWidget {
  const ConfirmedAppointments({super.key});

  @override
  State<ConfirmedAppointments> createState() => _ConfirmedAppointmentsState();
}

class _ConfirmedAppointmentsState extends State<ConfirmedAppointments>
    with TickerProviderStateMixin {
  bool hasAppointments = true;
  bool isLoading = true;
  String? errorMessage;
  List<Map<String, dynamic>> appointments = [];
  List<CustomPopupMenuController> _controllers = [];
  late AnimationController _buttonAnimationController;
  late Animation<double> _buttonAnimation;

  @override
  void initState() {
    super.initState();
    _buttonAnimationController = AnimationController(
      duration: Duration(milliseconds: 150),
      vsync: this,
    );
    _buttonAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _buttonAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    _fetchConfirmedAppointments();
  }

  @override
  void dispose() {
    _buttonAnimationController.dispose();
    super.dispose();
  }

  Future<void> _fetchConfirmedAppointments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    final result = await AppointmentService().fetchAppointments(
      userType: 'plant_parent',
      appointmentSlotStatus: 'confirmed',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      print(data);
      setState(() {
        appointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        hasAppointments = appointments.isNotEmpty;
        isLoading = false;
        _controllers = List.generate(
          appointments.length,
          (index) => CustomPopupMenuController(),
        );
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Failed to fetch appointments';
        isLoading = false;
        hasAppointments = false;
      });
    }
  }

  Widget _buildPopupMenu(String appointmentId, int index) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 200),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * value),
          child: Opacity(
            opacity: value,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15 * value),
                    blurRadius: 20,
                    offset: Offset(0, 8),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    _controllers[index].hideMenu();
                    _showCancelDialog(context, appointmentId);
                  },
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.cancel_outlined,
                            color: Colors.red[600],
                            size: 18,
                          ),
                        ),
                        SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Cancel Appointment',
                              style: TextStyle(
                                fontFamily: 'Outfit-SemiBold',
                                fontSize: 14,
                                color: Colors.black87,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Cancel this appointment',
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 12,
                                color: Colors.grey[600],
                                height: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Reschedule dialog logic
  void _showRescheduleDialog(
    BuildContext context,
    String sitterId,
    DateTime appointmentStartDateTime,
    DateTime appointmentEndDateTime,
    String appointmentId,
  ) {
    RescheduleAppointmentModal.show(
      context: context,
      appointmentId: appointmentId,
      appointmentStartDateTime: appointmentStartDateTime,
      appointmentEndDateTime: appointmentEndDateTime,
      userType: 'parent',
    );
  }

  // Cancel dialog logic
  void _showCancelDialog(BuildContext context, String appointmentId) {
    DateTime appointmentDateTime = DateTime(2025, 6, 2, 12, 0);
    DateTime now = DateTime.now();
    Duration difference = appointmentDateTime.difference(now);

    String refundPolicy;
    if (difference.inHours >= 48) {
      refundPolicy =
          'Since the appointment is more than 48 hours away, you will receive a 100% refund of service charges (platform fees retained).';
    } else {
      refundPolicy =
          'Since the appointment is less than 48 hours away, you will receive a 50% refund of service charges. Platform fees are retained, and of the retained service charges, 20% will be kept by the platform and 80% will go to the sitter.';
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            'Confirm Cancellation',
            style: TextStyle(fontFamily: 'Unbounded-Bold', fontSize: 20),
          ),
          content: Text(
            refundPolicy,
            style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'No, Keep',
                style: TextStyle(
                  color: AppColors.gray,
                  fontFamily: 'Outfit-Bold',
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryButton,
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder:
                      (context) => Center(child: CircularProgressIndicator()),
                );
                final result = await AppointmentService().cancelAppointment(
                  appointmentId,
                  userType: 'parent',
                );
                Navigator.of(context).pop(); // Remove loading
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(result['message'] ?? 'Cancelled')),
                );
                if (result['success'] == true) {
                  _fetchConfirmedAppointments();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => CancelledAppointment(),
                    ),
                  );
                }
              },
              child: Text(
                'Yes, Cancel',
                style: TextStyle(
                  fontFamily: 'Outfit-Bold',
                  color: Colors.white,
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
        title: Text(
          'Confirmed Appointment',
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.cream,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.cream),
          onPressed: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => MainScreen()),
              (route) => false,
            );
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
              : hasAppointments
              ? ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.01,
                ),
                itemCount: appointments.length,
                itemBuilder: (context, index) {
                  var appointment = appointments[index];
                  final status = appointment['status'] ?? 'confirmed';

                  return AppointmentCardWidget(
                    appointment: appointment,
                    statusText:
                        status == 'confirmed' || status == 'paid'
                            ? 'CONFIRMED'
                            : null,
                    statusColor: AppColors.darkGreen,
                    statusBackgroundColor: Colors.green[200],
                    statusBorderColor: AppColors.darkGreen.withValues(
                      alpha: 0.3,
                    ),
                    primaryButtonText: 'RESCHEDULE',
                    secondaryButtonText: 'VIEW DETAILS',
                    showChatButton: true,
                    showMoreMenu: true,
                    isPrimaryButtonEnabled: true,
                    moreMenuWidget: _buildPopupMenu(
                      appointment['_id'] ?? '',
                      index,
                    ),
                    popupController:
                        index < _controllers.length
                            ? _controllers[index]
                            : null,
                    buttonAnimationController: _buttonAnimationController,
                    buttonAnimation: _buttonAnimation,
                    onPrimaryButtonPressed: () {
                      _showRescheduleDialog(
                        context,
                        appointment['plant_sitter']['_id'],
                        DateTime.parse(appointment['appointment_start_date']),
                        DateTime.parse(appointment['appointment_end_date']),
                        appointment['_id'] ?? '',
                      );
                    },
                    onSecondaryButtonPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => AppointmentOverview(
                                appointmentId: appointment['_id'] ?? '',
                              ),
                        ),
                      );
                    },
                    onChatButtonPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder:
                              (context) => ChatScreen(
                                receiverFirstName:
                                    appointment['plant_sitter']['first_name'],
                                receiverLastName:
                                    appointment['plant_sitter']['last_name'],
                                receiverId: appointment['plant_sitter']['_id'],
                                appointmentId: appointment['_id'],
                                appointmentSlotId:
                                    appointment['appointment_slots']["_id"],
                              ),
                        ),
                      );
                    },
                  );
                },
              )
              : EmptyState(
                title: "No Appointments Yet",
                subtitle:
                    "Your confirmed appointments will appear here. Start by finding the perfect plant sitter for your green friends!",
                imageAsset: 'assets/images/plant.png',
                buttonText: 'FIND A SITTER',
                buttonIconAsset: 'assets/icons/plant.svg',
                onButtonPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) {
                        return Bookappointment();
                      },
                    ),
                  );
                },
                infoText: "Need help? Contact our support team",
                infoIcon: Icons.info_outline,
              ),
    );
  }
}
