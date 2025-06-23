import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-overview.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-cancelled.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/sitter-pages/rescheduling-screen.dart';
import 'package:leaf_em/widgets/empty-state-sitter.dart';
import 'package:leaf_em/widgets/appointment_card_widget.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';
import 'package:leaf_em/widgets/reschedule_appointment_modal.dart';
import 'package:intl/intl.dart';

class SitterConfirmedAppointment extends StatefulWidget {
  const SitterConfirmedAppointment({super.key});

  @override
  State<SitterConfirmedAppointment> createState() =>
      _SitterConfirmedAppointmentState();
}

class _SitterConfirmedAppointmentState extends State<SitterConfirmedAppointment>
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
      userType: 'plant_sitter',
      appointmentSlotStatus: 'confirmed',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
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

  void _showRescheduleDialog(
    BuildContext context,
    Map<String, dynamic> appointment,
  ) {
    // Extract and format date and time from appointment
    String appointmentDateStr = '';
    String appointmentStartTimeStr = '';
    String appointmentEndTimeStr = '';

    if (appointment['appointment_start_date'] != null) {
      final startDate = DateTime.tryParse(
        appointment['appointment_start_date'],
      );
      if (startDate != null) {
        final localStartDate = startDate.toLocal();
        appointmentDateStr = DateFormat('yyyy-MM-dd').format(localStartDate);
        appointmentStartTimeStr = DateFormat('h:mm a').format(localStartDate);
      }
    }
    if (appointment['appointment_end_date'] != null) {
      final endDate = DateTime.tryParse(appointment['appointment_end_date']);
      if (endDate != null) {
        final localEndDate = endDate.toLocal();
        appointmentEndTimeStr = DateFormat('h:mm a').format(localEndDate);
      }
    }

    DateTime appointmentStartDateTime =
        DateTime.tryParse(appointment['appointment_start_date'] ?? '') ??
        DateTime.now();
    DateTime appointmentEndDateTime =
        DateTime.tryParse(appointment['appointment_end_date'] ?? '') ??
        DateTime.now();

    RescheduleAppointmentModal.show(
      context: context,
      appointmentId: appointment['_id'] ?? '',
      appointmentStartDateTime: appointmentStartDateTime,
      appointmentEndDateTime: appointmentEndDateTime,
      userType: 'sitter',
      appointmentDateStr: appointmentDateStr,
      appointmentStartTimeStr: appointmentStartTimeStr,
      appointmentEndTimeStr: appointmentEndTimeStr,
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
        final screenWidth = MediaQuery.of(context).size.width;
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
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
                  userType: 'sitter',
                );
                Navigator.of(context).pop(); // Remove loading
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(result['message'] ?? 'Cancelled')),
                );
                if (result['success'] == true) {
                  _fetchConfirmedAppointments();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => SitterCancelled()),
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
              : appointments.isNotEmpty
              ? ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.01,
                ),
                itemCount: appointments.length,
                itemBuilder: (context, index) {
                  var appointment = appointments[index];
                  final status = appointment['status'] ?? 'confirmed';

                  // Create a modified appointment object for the card widget
                  // Since the sitter version shows plant_parent info, we need to structure it properly
                  Map<String, dynamic> cardAppointment = Map.from(appointment);
                  if (appointment['plant_parent'] != null) {
                    cardAppointment['plant_sitter'] =
                        appointment['plant_parent'];
                  }

                  return AppointmentCardWidget(
                    appointment: cardAppointment,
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
                      _showRescheduleDialog(context, appointment);
                    },
                    onSecondaryButtonPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => AppointmentOverview(
                                showButtonsAndText: false,
                                appointmentId: appointment['_id'] ?? '',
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
                    "Your confirmed appointments will appear here. You can check out the appointment details and chat with the plant parent to get started!",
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
