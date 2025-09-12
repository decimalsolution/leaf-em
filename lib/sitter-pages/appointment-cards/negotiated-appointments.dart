import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/widgets/appointment_popup_menus.dart';
import 'package:leaf_em/sitter-pages/appointment-overview.dart';
import 'package:leaf_em/screens/main-navigation.dart';

class NegotiatedAppointments extends StatefulWidget {
  final String userType;
  const NegotiatedAppointments({super.key, required this.userType});

  @override
  State<NegotiatedAppointments> createState() => _NegotiatedAppointmentsState();
}

class _NegotiatedAppointmentsState extends State<NegotiatedAppointments> {
  Key _appointmentListKey = UniqueKey();

  // Track loading states for each appointment
  Map<String, bool> _primaryButtonLoadingStates = {};
  Map<String, bool> _secondaryButtonLoadingStates = {};
  Map<String, bool> _chatButtonLoadingStates = {};

  bool _isPrimaryButtonLoading(String appointmentId) {
    return _primaryButtonLoadingStates[appointmentId] ?? false;
  }

  bool _isSecondaryButtonLoading(String appointmentId) {
    return _secondaryButtonLoadingStates[appointmentId] ?? false;
  }

  bool _isChatButtonLoading(String appointmentId) {
    return _chatButtonLoadingStates[appointmentId] ?? false;
  }

  void _setPrimaryButtonLoading(String appointmentId, bool loading) {
    if (mounted) {
      setState(() {
        _primaryButtonLoadingStates[appointmentId] = loading;
      });
    }
  }

  void _setSecondaryButtonLoading(String appointmentId, bool loading) {
    if (mounted) {
      setState(() {
        _secondaryButtonLoadingStates[appointmentId] = loading;
      });
    }
  }

  // Method to refresh the appointment list
  void _refreshAppointmentList() {
    if (mounted) {
      setState(() {
        _appointmentListKey = UniqueKey(); // Force rebuild
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppointmentListScreen(
      key: _appointmentListKey,
      config: AppointmentListConfig(
        title: 'Negotiated Appointments',
        userType: widget.userType,
        appointmentSlotStatus: 'negotiated',
        appointmentApprovalStatus: 'pending',
        primaryButtonText: 'View Details',
        secondaryButtonText: 'Cancel',
        showChatButton: true,
        showMoreMenu: true,
        moreMenuBuilder: (appointmentId, index, controllers, appointment) {
          return AppointmentPopupMenus.buildCancelAppointmentMenu(
            context: context,
            appointmentId: appointmentId,
            index: index,
            controllers: controllers,
            onAppointmentCancelled: () {
              // Handle refresh - this could be enhanced to trigger a specific tab refresh
              _refreshAppointmentList();
            },
          );
        },
        onPrimaryButtonPressed: (appointment) {
          final appointmentId = appointment['_id'] ?? appointment['id'];
          _setPrimaryButtonLoading(appointmentId, true);

          Navigator.of(context)
              .push(
                MaterialPageRoute(
                  builder:
                      (context) => AppointmentOverview(
                        appointmentId: appointment['_id'],
                      ),
                ),
              )
              .then((_) {
                _setPrimaryButtonLoading(appointmentId, false);
              });
        },
        onSecondaryButtonPressed: (appointment) {
          final appointmentId = appointment['_id'] ?? appointment['id'];
          _setSecondaryButtonLoading(appointmentId, true);

          _showCancelConfirmationDialog(context, appointmentId);
        },
        isPrimaryButtonLoading: (appointment) {
          final appointmentId = appointment['_id'] ?? appointment['id'];
          return _isPrimaryButtonLoading(appointmentId);
        },
        isSecondaryButtonLoading: (appointment) {
          final appointmentId = appointment['_id'] ?? appointment['id'];
          return _isSecondaryButtonLoading(appointmentId);
        },
        isChatButtonLoading: (appointment) {
          final appointmentId = appointment['_id'] ?? appointment['id'];
          return _isChatButtonLoading(appointmentId);
        },
        emptyStateConfig: EmptyStateConfig(
          title: "No Negotiated Appointments",
          subtitle:
              "Your negotiated appointments will appear here. Start by finding the perfect plant parent to help!",
          imageAsset: 'assets/images/plant.png',
          buttonText: 'FIND A PARENT',
          buttonIconAsset: 'assets/icons/plant.svg',
          onButtonPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => MainScreen(initialIndex: 0),
              ),
            );
          },
          infoText: "Need help? Contact our support team",
          infoIcon: Icons.info_outline,
          isSitterEmptyState: true,
        ),
      ),
    );
  }

  void _showCancelConfirmationDialog(
    BuildContext context,
    String appointmentId,
  ) {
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
                _setSecondaryButtonLoading(appointmentId, false);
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
                Navigator.of(context).pop();
                // Handle cancellation - you may want to implement actual cancellation logic here
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Appointment cancelled')),
                );
                _setSecondaryButtonLoading(appointmentId, false);
                _refreshAppointmentList();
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
}
