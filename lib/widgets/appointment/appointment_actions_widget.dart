import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/appointment_overview_helpers.dart';
import 'package:leaf_em/widgets/dialogs/accept_confirmation_dialog.dart';
import 'package:leaf_em/widgets/dialogs/reject_confirmation_dialog.dart';

class AppointmentActionsWidget extends StatelessWidget {
  final Map<String, dynamic>? appointmentData;
  final String userType;
  final bool isAccepted;
  final bool saveChanges;
  final bool isAcceptLoading;
  final bool isRejectLoading;
  final VoidCallback onAccept;
  final VoidCallback? onAcceptAll;
  final VoidCallback onReject;
  final VoidCallback? onRejectAll;

  const AppointmentActionsWidget({
    super.key,
    required this.appointmentData,
    required this.userType,
    required this.isAccepted,
    required this.saveChanges,
    required this.isAcceptLoading,
    required this.isRejectLoading,
    required this.onAccept,
    this.onAcceptAll,
    required this.onReject,
    this.onRejectAll,
  });

  @override
  Widget build(BuildContext context) {
    if (isAccepted) {
      return _buildAcceptedState();
    }

    final showButtons = _shouldShowActionButtons();
    if (!showButtons) {
      return const SizedBox.shrink();
    }

    final isRescheduledByMe = _isRescheduledByMe();
    if (isRescheduledByMe) {
      return _buildWaitingState();
    }

    return _buildActionButtons(context);
  }

  bool _shouldShowActionButtons() {
    final isRequestedAppointment =
        appointmentData?['summary'] != null &&
        appointmentData?['summary']['status'] == 'requested' &&
        appointmentData?['summary']['approvalStatus'] == 'pending' &&
        userType == 'plant_sitter';

    final isRescheduledAppointment =
        appointmentData?['summary'] != null &&
        appointmentData?['summary']['status'] == 'rescheduled' &&
        appointmentData?['summary']['approvalStatus'] == 'pending';

    final isRenegotiated =
        appointmentData?['summary'] != null &&
        appointmentData?['summary']['status'] == 'negotiated' &&
        appointmentData?['summary']['approvalStatus'] == 'pending' &&
        userType == 'plant_parent';

    return isRequestedAppointment || isRescheduledAppointment || isRenegotiated;
  }

  bool _isRescheduledByMe() {
    final isRescheduledAppointment =
        appointmentData?['summary'] != null &&
        appointmentData?['summary']['status'] == 'rescheduled' &&
        appointmentData?['summary']['approvalStatus'] == 'pending';

    return isRescheduledAppointment &&
        appointmentData?['appointmentSlot']['rescheduledBy'] == userType;
  }

  Widget _buildAcceptedState() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green[100]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.green[100],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.check_circle_outline,
              color: Colors.green[700],
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "Appointment accepted! Please wait for the parent to make payment.",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 14,
                color: Colors.green[800],
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaitingState() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[100]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue[100],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.info_outline, color: Colors.blue[700], size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "Waiting for ${userType == 'plant_sitter' ? 'parent' : 'sitter'} to accept your appointment request. You'll be able to make payment once they confirm.",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 14,
                color: Colors.blue[800],
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final isRenegotiated = AppointmentOverviewHelpers.isNegotiation(
      appointmentData,
      userType,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header text
          Text(
            isRenegotiated
                ? 'Review this renegotiation request'
                : 'Review this appointment request',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-SemiBold',
              color: AppColors.darkGreen,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            isRenegotiated
                ? 'Sitter has requested a price change. Please review the request and accept or reject.'
                : 'You can accept as is or negotiate the pricing',
            style: TextStyle(
              fontSize: 13,
              fontFamily: 'Outfit',
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Warning for renegotiation rejection
          if (isRenegotiated && !isAccepted) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: Colors.red[600],
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'If you reject this renegotiation request, the appointment will be cancelled.',
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 14,
                        color: Colors.grey[700],
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Action buttons
          Row(
            children: [
              // Reject button
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed:
                        isRejectLoading
                            ? null
                            : () => _showRejectDialog(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.red[600],
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      side: BorderSide(color: Colors.red[300]!, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child:
                        isRejectLoading
                            ? SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.red[600]!,
                                ),
                              ),
                            )
                            : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.close_rounded,
                                  size: 20,
                                  color: Colors.red[600],
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Reject',
                                  style: TextStyle(
                                    fontFamily: 'Outfit-SemiBold',
                                    fontSize: 16,
                                    color: Colors.red[600],
                                  ),
                                ),
                              ],
                            ),
                  ),
                ),
              ),

              const SizedBox(width: 16),

              // Accept button
              Expanded(
                flex: 2,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: LinearGradient(
                      colors: [
                        AppColors.lightGreen,
                        AppColors.lightGreen.withOpacity(0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.lightGreen.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed:
                        isAcceptLoading
                            ? null
                            : () => _showAcceptDialog(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child:
                        isAcceptLoading
                            ? SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                            : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 20,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  saveChanges ? 'Send Negotiation' : 'Accept',
                                  style: TextStyle(
                                    fontFamily: 'Outfit-Bold',
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                  ),
                ),
              ),
            ],
          ),

          // Info text - only show when changes are made
          if (saveChanges) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.lightGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.lightGreen.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.mediumGreen,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your pricing changes will be sent to the parent for approval',
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Outfit',
                        color: AppColors.mediumGreen,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showAcceptDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      builder: (BuildContext context) {
        return AcceptConfirmationDialog(
          appointmentData: appointmentData,
          userType: userType,
          saveChanges: saveChanges,
          isAcceptLoading: isAcceptLoading,
          onAccept: onAccept,
          onAcceptAll: onAcceptAll,
          onCancel: () => Navigator.of(context).pop(),
        );
      },
    );
  }

  void _showRejectDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      builder: (BuildContext context) {
        return RejectConfirmationDialog(
          appointmentData: appointmentData,
          isRejectLoading: isRejectLoading,
          onReject: onReject,
          onRejectAll: onRejectAll,
          onCancel: () => Navigator.of(context).pop(),
        );
      },
    );
  }
}
