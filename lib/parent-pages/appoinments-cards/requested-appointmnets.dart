import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/cancelled-appointment.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-overview.dart';
import 'package:leaf_em/extras/book-appointment.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';
import 'package:leaf_em/parent-pages/appointment-screens/payment-overviewscreen.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/widgets/empty-state.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';
import 'package:leaf_em/widgets/appointment_card_widget.dart';

class RequestedAppointment extends StatefulWidget {
  const RequestedAppointment({super.key});

  @override
  State<RequestedAppointment> createState() => _RequestedAppointmentState();
}

class _RequestedAppointmentState extends State<RequestedAppointment>
    with TickerProviderStateMixin {
  bool hasRequestedAppointment = true;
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
    _fetchAppointments();
  }

  @override
  void dispose() {
    _buttonAnimationController.dispose();
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _fetchAppointments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    final result = await AppointmentService().fetchAppointments(
      userType: 'plant_parent',
      appointmentSlotStatus: 'requested',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      print('data: $data');
      setState(() {
        appointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        // Create individual controllers for each appointment
        _controllers = List.generate(
          appointments.length,
          (index) => CustomPopupMenuController(),
        );
        hasRequestedAppointment = appointments.isNotEmpty;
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

  Widget _buildPopupMenu(String appointmentId, int index) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 200),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * value), // Scale from 0.8 to 1.0
          child: Opacity(
            opacity: value, // Fade from 0 to 1
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(
                      0.15 * value,
                    ), // Animate shadow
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
            'Refund Policy',
            style: TextStyle(fontFamily: 'Unbounded-Bold', fontSize: 20),
          ),
          content: Text(
            refundPolicy,
            style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
          ),
          actions: [
            TextButton(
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
                  _fetchAppointments();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => CancelledAppointment(),
                    ),
                  );
                }
              },
              child: Text(
                'OK',
                style: TextStyle(
                  color: AppColors.gray,
                  fontFamily: 'Outfit-Bold',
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
            fontSize: 18,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.cream,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.cream),
          onPressed: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => MainScreen(userType: 'parent'),
              ),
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
              : hasRequestedAppointment
              ? ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.01,
                ),
                itemCount: appointments.length,
                itemBuilder: (context, index) {
                  var appointment = appointments[index];
                  final status =
                      appointment['appointment_slots']['status'] ?? 'pending';
                  final approvalStatus =
                      appointment['appointment_slots']['approval_status'] ??
                      'pending';
                  print("status: $status");
                  print('approvalStatus: $approvalStatus');

                  return AppointmentCardWidget(
                    appointment: appointment,
                    statusText:
                        approvalStatus == 'pending'
                            ? 'Pending'
                            : approvalStatus == 'accepted'
                            ? 'Payment Due'
                            : null,
                    statusColor:
                        approvalStatus == 'pending'
                            ? Color(0xFFE67E22)
                            : approvalStatus == 'accepted'
                            ? Color(0xFF27AE60)
                            : null,
                    statusBackgroundColor:
                        approvalStatus == 'pending'
                            ? Color(0xFFFFF4E6)
                            : approvalStatus == 'accepted'
                            ? Color(0xFFE8F5E8)
                            : null,
                    statusBorderColor:
                        approvalStatus == 'pending'
                            ? Color(0xFFFFB020).withOpacity(0.4)
                            : approvalStatus == 'accepted'
                            ? AppColors.green.withOpacity(0.4)
                            : null,
                    primaryButtonText: 'Make Payment',
                    secondaryButtonText: 'View Details',
                    showChatButton: true,
                    showMoreMenu: true,
                    isPrimaryButtonEnabled: approvalStatus != 'pending',
                    moreMenuWidget: _buildPopupMenu(appointment['_id'], index),
                    popupController: _controllers[index],
                    buttonAnimationController: _buttonAnimationController,
                    buttonAnimation: _buttonAnimation,
                    onPrimaryButtonPressed: () {
                      if (approvalStatus == 'pending') {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'This appointment is pending sitter confirmation.',
                            ),
                            backgroundColor: Colors.orange,
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => PaymentOverviewScreen(
                                  appointmentId: appointment['_id'],
                                ),
                          ),
                        );
                      }
                    },
                    onSecondaryButtonPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => AppointmentOverview(
                                appointmentId: appointment['_id'],
                              ),
                        ),
                      );
                    },
                    onChatButtonPressed: () {
                      // Add chat functionality here
                    },
                  );
                },
              )
              : EmptyState(
                title: "No Appointments Yet",
                subtitle:
                    "Your requested appointments will appear here. Start by finding the perfect plant sitter for your green friends!",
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
