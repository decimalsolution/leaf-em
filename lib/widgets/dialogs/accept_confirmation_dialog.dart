import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/appointment_overview_helpers.dart';

class AcceptConfirmationDialog extends StatefulWidget {
  final Map<String, dynamic>? appointmentData;
  final String userType;
  final bool saveChanges;
  final Future<void> Function() onAccept;
  final Future<void> Function()? onAcceptAll;
  final VoidCallback onCancel;

  const AcceptConfirmationDialog({
    super.key,
    required this.appointmentData,
    required this.userType,
    required this.saveChanges,
    required this.onAccept,
    this.onAcceptAll,
    required this.onCancel,
  });

  @override
  State<AcceptConfirmationDialog> createState() =>
      _AcceptConfirmationDialogState();
}

class _AcceptConfirmationDialogState extends State<AcceptConfirmationDialog> {
  bool _isAcceptLoading = false;

  void _handleAccept() async {
    if (_isAcceptLoading) return;

    setState(() {
      _isAcceptLoading = true;
    });

    try {
      await widget.onAccept();
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      // Error handling is done by the parent
    } finally {
      if (mounted) {
        setState(() {
          _isAcceptLoading = false;
        });
      }
    }
  }

  void _handleAcceptAll() async {
    if (widget.onAcceptAll == null || _isAcceptLoading) return;

    setState(() {
      _isAcceptLoading = true;
    });

    try {
      await widget.onAcceptAll!();
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      // Error handling is done by the parent
    } finally {
      if (mounted) {
        setState(() {
          _isAcceptLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final availableHeight = screenHeight - keyboardHeight - 40;

    final isNegotiation = AppointmentOverviewHelpers.isNegotiation(
      widget.appointmentData,
      widget.userType,
    );
    final isNegotiating = AppointmentOverviewHelpers.isNegotiating(
      widget.appointmentData,
      widget.userType,
      widget.saveChanges,
    );

    final showRecurringOptions =
        AppointmentOverviewHelpers.shouldShowRecurringOptions(
          widget.appointmentData,
        );

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(20),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: screenWidth * 0.9,
          maxHeight: availableHeight,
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(isNegotiating, isNegotiation),
              _buildContent(showRecurringOptions, isNegotiating, isNegotiation),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isNegotiating, bool isNegotiation) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.mediumGreen, AppColors.lightGreen],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Container(
              margin: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isNegotiating
                    ? Icons.handshake_rounded
                    : Icons.check_circle_rounded,
                color: AppColors.mediumGreen,
                size: 32,
              ),
            ),
          ),
          SizedBox(height: 16),
          Text(
            isNegotiating
                ? 'Send Negotiation?'
                : isNegotiation
                ? 'Accept Negotiation?'
                : 'Accept Appointment?',
            style: TextStyle(
              fontFamily: 'Unbounded-Bold',
              fontSize: 20,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 6),
          Text(
            isNegotiating
                ? 'Your pricing changes will be sent to the parent'
                : isNegotiation
                ? 'Confirm the negotiated pricing'
                : 'Confirm this appointment request',
            style: TextStyle(
              fontFamily: 'Outfit-Medium',
              fontSize: 16,
              color: Colors.white.withOpacity(0.9),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    bool showRecurringOptions,
    bool isNegotiating,
    bool isNegotiation,
  ) {
    return Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isNegotiating
                ? 'The parent will review your pricing changes and decide whether to accept or decline.'
                : isNegotiation
                ? 'By accepting, you agree to the negotiated pricing terms provided by the plant sitter.'
                : 'By accepting, you commit to providing the requested services at the agreed time and location.',
            style: TextStyle(
              fontFamily: 'Outfit',
              fontSize: 15,
              color: Colors.grey[700],
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),

          if (showRecurringOptions) ...[
            SizedBox(height: 20),
            _buildRecurringInfo(),
          ],

          SizedBox(height: 32),

          // Action buttons
          if (showRecurringOptions)
            _buildRecurringButtons(isNegotiating, isNegotiation)
          else
            _buildStandardButtons(isNegotiating, isNegotiation),
        ],
      ),
    );
  }

  Widget _buildRecurringInfo() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!, width: 1),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.repeat_rounded,
                color: AppColors.mediumGreen,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Recurring Appointment Series',
                style: TextStyle(
                  fontFamily: 'Outfit-SemiBold',
                  fontSize: 14,
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Choose to accept just this appointment or all recurring appointments in the series.',
            style: TextStyle(
              fontFamily: 'Outfit',
              fontSize: 13,
              color: Colors.grey[600],
              height: 1.3,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRecurringButtons(bool isNegotiating, bool isNegotiation) {
    return Column(
      children: [
        // Accept all recurring appointments (Primary action)
        Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: 12),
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
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _isAcceptLoading ? null : _handleAcceptAll,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child:
                _isAcceptLoading
                    ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                    : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.repeat_rounded, size: 20),
                        SizedBox(width: 10),
                        Text(
                          isNegotiating
                              ? 'Send for All Recurring'
                              : 'Accept All Recurring',
                          style: TextStyle(
                            fontFamily: 'Outfit-Bold',
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
          ),
        ),
        // Accept just this appointment (Secondary action)
        Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: 16),
          child: OutlinedButton(
            onPressed: _isAcceptLoading ? null : _handleAccept,
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 18),
              side: BorderSide(color: AppColors.lightGreen, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child:
                _isAcceptLoading
                    ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.lightGreen,
                        ),
                      ),
                    )
                    : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_rounded,
                          size: 18,
                          color: AppColors.lightGreen,
                        ),
                        SizedBox(width: 8),
                        Text(
                          isNegotiating
                              ? 'Send for Just This One'
                              : 'Accept Just This One',
                          style: TextStyle(
                            fontFamily: 'Outfit-SemiBold',
                            fontSize: 15,
                            color: AppColors.lightGreen,
                          ),
                        ),
                      ],
                    ),
          ),
        ),
        // Cancel button (Tertiary action)
        Container(
          width: double.infinity,
          child: TextButton(
            onPressed: widget.onCancel,
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Outfit-Medium',
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStandardButtons(bool isNegotiating, bool isNegotiation) {
    return Column(
      children: [
        // Accept button (Primary action)
        Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: 16),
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
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _isAcceptLoading ? null : _handleAccept,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child:
                _isAcceptLoading
                    ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                    : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isNegotiating
                              ? Icons.send_rounded
                              : Icons.check_rounded,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          isNegotiating
                              ? 'Send Negotiation'
                              : isNegotiation
                              ? 'Accept Negotiation'
                              : 'Accept Appointment',
                          style: TextStyle(
                            fontFamily: 'Outfit-Bold',
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
          ),
        ),
        // Cancel button (Secondary action)
        Container(
          width: double.infinity,
          child: TextButton(
            onPressed: widget.onCancel,
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Outfit-Medium',
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
