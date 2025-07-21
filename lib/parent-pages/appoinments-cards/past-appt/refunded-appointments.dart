import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/appointment_list_screen.dart';
import 'package:leaf_em/parent-pages/appointment-screens/book_appointment.dart';
import 'package:leaf_em/services/book_again_service.dart';
import 'package:leaf_em/utils/service-selection-state.dart';

class RefundedAppointments extends StatefulWidget {
  const RefundedAppointments({super.key});

  @override
  State<RefundedAppointments> createState() => _RefundedAppointmentsState();
}

class _RefundedAppointmentsState extends State<RefundedAppointments> {
  Key _appointmentListKey = UniqueKey();

  // Track loading states for each appointment
  Map<String, bool> _bookAgainLoadingStates = {};
  Map<String, bool> _chatButtonLoadingStates = {};

  bool _isBookAgainLoading(String appointmentId) {
    return _bookAgainLoadingStates[appointmentId] ?? false;
  }

  bool _isChatButtonLoading(String appointmentId) {
    return _chatButtonLoadingStates[appointmentId] ?? false;
  }

  void _setBookAgainLoading(String appointmentId, bool loading) {
    if (mounted) {
      setState(() {
        _bookAgainLoadingStates[appointmentId] = loading;
      });
    }
  }

  void _setChatButtonLoading(String appointmentId, bool loading) {
    if (mounted) {
      setState(() {
        _chatButtonLoadingStates[appointmentId] = loading;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppointmentListScreen(
      key: _appointmentListKey,
      config: AppointmentListConfig(
        title: 'Refunded Appointment',
        userType: 'plant_parent',
        appointmentSlotStatus: 'refunded',
        primaryButtonText: 'Book Again',
        showChatButton: false,
        showMoreMenu: false,
        onPrimaryButtonPressed: (appointment) async {
          final appointmentId = appointment['_id'] ?? appointment['id'];

          // Set loading state
          _setBookAgainLoading(appointmentId, true);

          try {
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
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      result['message'] ?? 'Failed to fetch appointment data',
                    ),
                  ),
                );
              }
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
            }
          } finally {
            // Clear loading state
            if (mounted) {
              _setBookAgainLoading(appointmentId, false);
            }
          }
        },

        // Add loading state callbacks
        isPrimaryButtonLoading: (appointment) {
          final appointmentId = appointment['_id'] ?? appointment['id'];
          return _isBookAgainLoading(appointmentId);
        },

        isChatButtonLoading: (appointment) {
          final appointmentId = appointment['_id'] ?? appointment['id'];
          return _isChatButtonLoading(appointmentId);
        },

        emptyStateConfig: EmptyStateConfig(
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
      ),
    );
  }
}
