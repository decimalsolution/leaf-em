import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-overview.dart';
import 'package:leaf_em/parent-pages/appointment-screens/payment-overviewscreen.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-cancelled.dart';
import 'package:leaf_em/sitter-pages/sitter-appointment-overview.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/empty-state-sitter.dart';
import 'package:leaf_em/widgets/empty-state.dart';
import 'package:leaf_em/widgets/appointment_card_widget.dart';
import 'package:intl/intl.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';

class PendingAppointments extends StatefulWidget {
  final String userType;
  const PendingAppointments({super.key, required this.userType});

  @override
  State<PendingAppointments> createState() => _PendingAppointmentsState();
}

class _PendingAppointmentsState extends State<PendingAppointments>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _buttonAnimationController;
  late Animation<double> _buttonAnimation;
  List<CustomPopupMenuController> _acceptedControllers = [];

  // Negotiated appointments state
  bool hasNegotiatedAppointments = true;
  bool isLoadingNegotiated = true;
  String? errorMessageNegotiated;
  List<Map<String, dynamic>> negotiatedAppointments = [];

  // Accepted appointments state
  bool hasAcceptedAppointments = true;
  bool isLoadingAccepted = true;
  String? errorMessageAccepted;
  List<Map<String, dynamic>> acceptedAppointments = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
    _fetchNegotiatedAppointments();
    _fetchAcceptedAppointments();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _buttonAnimationController.dispose();
    for (var controller in _acceptedControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _fetchNegotiatedAppointments() async {
    setState(() {
      isLoadingNegotiated = true;
      errorMessageNegotiated = null;
    });
    final result = await AppointmentService().fetchAppointments(
      userType: widget.userType,
      appointmentSlotStatus: 'negotiated',
      appointmentApprovalStatus: 'pending',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      setState(() {
        negotiatedAppointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        hasNegotiatedAppointments = negotiatedAppointments.isNotEmpty;
        isLoadingNegotiated = false;
      });
    } else {
      setState(() {
        errorMessageNegotiated =
            result['message'] ?? 'Failed to fetch negotiated appointments';
        isLoadingNegotiated = false;
        hasNegotiatedAppointments = false;
      });
    }
  }

  Future<void> _fetchAcceptedAppointments() async {
    setState(() {
      isLoadingAccepted = true;
      errorMessageAccepted = null;
    });
    final result = await AppointmentService().fetchAppointments(
      userType: widget.userType,
      appointmentSlotStatus: 'requested',
      appointmentApprovalStatus: 'accepted',
    );
    if (result['success'] == true && result['data'] != null) {
      final List<dynamic> data = result['data'];
      setState(() {
        acceptedAppointments =
            data.map((json) => Map<String, dynamic>.from(json)).toList();
        // Create individual controllers for each accepted appointment
        _acceptedControllers = List.generate(
          acceptedAppointments.length,
          (index) => CustomPopupMenuController(),
        );
        hasAcceptedAppointments = acceptedAppointments.isNotEmpty;
        isLoadingAccepted = false;
      });
    } else {
      setState(() {
        errorMessageAccepted =
            result['message'] ?? 'Failed to fetch accepted appointments';
        isLoadingAccepted = false;
        hasAcceptedAppointments = false;
      });
    }
  }

  void _showCancelConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Cancel Appointment',
            style: TextStyle(
              fontFamily: 'Unbounded-Medium',
              fontSize: 18,
              color: AppColors.mediumGreen,
            ),
          ),
          content: Text(
            'Are you sure you want to cancel this appointment?',
            style: TextStyle(fontFamily: 'Outfit', fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'NO',
                style: TextStyle(
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => SitterCancelled()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryButton,
              ),
              child: Text(
                'CANCEL',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Outfit-Medium',
                ),
              ),
            ),
          ],
        );
      },
    );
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
                    _acceptedControllers[index].hideMenu();
                    _showCancelConfirmationDialog();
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

  Widget _buildAcceptedAppointmentsList() {
    final screenWidth = MediaQuery.of(context).size.width;

    if (isLoadingAccepted) {
      return Center(child: CircularProgressIndicator());
    }

    if (errorMessageAccepted != null) {
      return Center(
        child: Text(
          errorMessageAccepted!,
          style: TextStyle(fontFamily: 'Outfit'),
        ),
      );
    }

    if (hasAcceptedAppointments) {
      return ListView.builder(
        padding: EdgeInsets.all(screenWidth * 0.03),
        itemCount: acceptedAppointments.length,
        itemBuilder: (context, index) {
          var appointment = acceptedAppointments[index];
          return AppointmentCardWidget(
            appointment: appointment,
            statusText: 'Payment Due',
            statusColor: Color(0xFF27AE60),
            statusBackgroundColor: Color(0xFFE8F5E8),
            statusBorderColor: AppColors.green.withOpacity(0.4),
            primaryButtonText:
                widget.userType == 'plant_sitter'
                    ? 'View Details'
                    : 'Make Payment',
            secondaryButtonText:
                widget.userType == 'plant_sitter' ? null : 'View Details',
            showChatButton: true,
            showMoreMenu: true,
            isPrimaryButtonEnabled:
                true, // Payment button is enabled for accepted appointments
            moreMenuWidget: _buildPopupMenu(appointment['_id'], index),
            popupController: _acceptedControllers[index],
            buttonAnimationController: _buttonAnimationController,
            buttonAnimation: _buttonAnimation,
            onPrimaryButtonPressed: () {
              if (widget.userType == 'plant_sitter') {
                // For sitters, primary button is "View Details"
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder:
                        (context) => SitterAppointmentOverview(
                          appointmentId: appointment['_id'],
                          userType: "plant_sitter",
                        ),
                  ),
                );
              } else {
                // For parents, primary button is "Make Payment"
                if (appointment['approvalStatus'] == 'pending') {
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
              }
            },
            onSecondaryButtonPressed:
                widget.userType == 'sitter'
                    ? null
                    : () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder:
                              (context) => AppointmentOverview(
                                appointmentId: appointment['_id'],
                              ),
                        ),
                      );
                    },
          );
        },
      );
    }

    return EmptyStateSitter(
      title: "No Accepted Appointments",
      subtitle:
          "Your accepted appointments will appear here. Start by finding the perfect plant parent to help!",
      imageAsset: 'assets/images/plant.png',
      buttonText: 'FIND A PARENT',
      buttonIconAsset: 'assets/icons/plant.svg',
      onButtonPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => MainScreen(initialIndex: 0)),
        );
      },
      infoText: "Need help? Contact our support team",
      infoIcon: Icons.info_outline,
    );
  }

  Widget _buildAppointmentList({
    required bool isLoading,
    required String? errorMessage,
    required bool hasAppointments,
    required List<Map<String, dynamic>> appointments,
    required String statusText,
    required Color? statusColor,
    required Color? statusBackgroundColor,
    required Color? statusBorderColor,
    required String emptyStateTitle,
    required String emptyStateSubtitle,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Text(errorMessage, style: TextStyle(fontFamily: 'Outfit')),
      );
    }

    if (hasAppointments) {
      return ListView.builder(
        padding: EdgeInsets.all(screenWidth * 0.03),
        itemCount: appointments.length,
        itemBuilder: (context, index) {
          var appointment = appointments[index];
          return AppointmentCardWidget(
            appointment: appointment,
            statusText: statusText,
            statusColor: statusColor,
            statusBackgroundColor: statusBackgroundColor,
            statusBorderColor: statusBorderColor,
            primaryButtonText: 'VIEW DETAILS',
            secondaryButtonText: 'CANCEL',
            showChatButton: true,
            onPrimaryButtonPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (context) => SitterAppointmentOverview(
                        appointmentId: appointment['_id'],
                        userType: widget.userType,
                      ),
                ),
              );
            },
            onSecondaryButtonPressed: _showCancelConfirmationDialog,
          );
        },
      );
    }

    return EmptyStateSitter(
      title: emptyStateTitle,
      subtitle: emptyStateSubtitle,
      imageAsset: 'assets/images/plant.png',
      buttonText: 'FIND A PARENT',
      buttonIconAsset: 'assets/icons/plant.svg',
      onButtonPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => MainScreen(initialIndex: 0)),
        );
      },
      infoText: "Need help? Contact our support team",
      infoIcon: Icons.info_outline,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        titleSpacing: -screenWidth * 0.03,
        title: Text(
          'Pending Appointments',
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
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.cream,
          unselectedLabelColor: AppColors.cream.withOpacity(0.6),
          indicatorColor: AppColors.cream,
          labelStyle: TextStyle(fontFamily: 'Outfit-Medium', fontSize: 16),
          unselectedLabelStyle: TextStyle(
            fontFamily: 'Outfit-Medium',
            fontSize: 16,
          ),
          tabs: [
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Accepted'),
                  if (acceptedAppointments.isNotEmpty) ...[
                    SizedBox(width: 8),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: AppColors.cream,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${acceptedAppointments.length}',
                          style: TextStyle(
                            color: AppColors.darkGreen,
                            fontSize: 12,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Negotiated'),
                  if (negotiatedAppointments.isNotEmpty) ...[
                    SizedBox(width: 8),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: AppColors.cream,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${negotiatedAppointments.length}',
                          style: TextStyle(
                            color: AppColors.darkGreen,
                            fontSize: 12,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Accepted Appointments Tab
          _buildAcceptedAppointmentsList(),
          // Negotiated Appointments Tab
          _buildAppointmentList(
            isLoading: isLoadingNegotiated,
            errorMessage: errorMessageNegotiated,
            hasAppointments: hasNegotiatedAppointments,
            appointments: negotiatedAppointments,
            statusText: 'NEGOTIATED',
            statusColor: Colors.blue[700],
            statusBackgroundColor: Colors.blue[200],
            statusBorderColor: Colors.blue[300],
            emptyStateTitle: "No Negotiated Appointments",
            emptyStateSubtitle:
                "Your negotiated appointments will appear here. Start by finding the perfect plant parent to help!",
          ),
        ],
      ),
    );
  }
}
