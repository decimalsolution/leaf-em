import 'package:flutter/material.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/widgets/appointment_popup_menus.dart';
import 'package:leaf_em/parent-pages/appointment-screens/payment-overviewscreen.dart';
import 'package:leaf_em/sitter-pages/appointment-overview.dart';
import 'package:leaf_em/screens/main-navigation.dart';

class AcceptedAppointments extends StatefulWidget {
  final String userType;
  const AcceptedAppointments({super.key, required this.userType});

  @override
  State<AcceptedAppointments> createState() => _AcceptedAppointmentsState();
}

class _AcceptedAppointmentsState extends State<AcceptedAppointments> {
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
        title: 'Accepted Appointments',
        userType: widget.userType,
        appointmentSlotStatus: 'requested',
        appointmentApprovalStatus: 'accepted',
        primaryButtonText:
            widget.userType == 'plant_sitter' ? 'View Details' : 'Make Payment',
        secondaryButtonText:
            widget.userType == 'plant_sitter' ? null : 'View Details',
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

          if (widget.userType == 'plant_sitter') {
            // For sitters, primary button is "View Details"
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
          } else {
            // For parents, primary button is "Make Payment"
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => PaymentOverviewScreen(
                      appointmentId: appointment['_id'],
                    ),
              ),
            ).then((_) {
              _setPrimaryButtonLoading(appointmentId, false);
            });
          }
        },
        onSecondaryButtonPressed:
            widget.userType == 'plant_sitter'
                ? null
                : (appointment) {
                  final appointmentId = appointment['_id'] ?? appointment['id'];
                  _setSecondaryButtonLoading(appointmentId, true);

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
                        _setSecondaryButtonLoading(appointmentId, false);
                      });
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
          title: "No Accepted Appointments",
          subtitle:
              "Your accepted appointments will appear here. Start by finding the perfect plant parent to help!",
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
}
