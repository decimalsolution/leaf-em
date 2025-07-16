import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/appointment_overview_helpers.dart';

class RejectConfirmationDialog extends StatefulWidget {
  final Map<String, dynamic>? appointmentData;
  final Future<void> Function() onReject;
  final Future<void> Function()? onRejectAll;
  final VoidCallback onCancel;

  const RejectConfirmationDialog({
    super.key,
    required this.appointmentData,
    required this.onReject,
    this.onRejectAll,
    required this.onCancel,
  });

  @override
  State<RejectConfirmationDialog> createState() =>
      _RejectConfirmationDialogState();
}

class _RejectConfirmationDialogState extends State<RejectConfirmationDialog> {
  bool _isRejectLoading = false;

  void _handleReject() async {
    if (_isRejectLoading) return;

    setState(() {
      _isRejectLoading = true;
    });

    try {
      await widget.onReject();
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      // Error handling is done by the parent
    } finally {
      if (mounted) {
        setState(() {
          _isRejectLoading = false;
        });
      }
    }
  }

  void _handleRejectAll() async {
    if (widget.onRejectAll == null || _isRejectLoading) return;

    setState(() {
      _isRejectLoading = true;
    });

    try {
      await widget.onRejectAll!();
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      // Error handling is done by the parent
    } finally {
      if (mounted) {
        setState(() {
          _isRejectLoading = false;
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
            children: [_buildHeader(), _buildContent(showRecurringOptions)],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.coral, AppColors.coral.withOpacity(0.8)],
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
                Icons.cancel_rounded,
                color: AppColors.coral,
                size: 32,
              ),
            ),
          ),
          SizedBox(height: 16),
          Text(
            'Reject Appointment?',
            style: TextStyle(
              fontFamily: 'Unbounded-Bold',
              fontSize: 20,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 6),
          Text(
            'This action cannot be undone',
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

  Widget _buildContent(bool showRecurringOptions) {
    return Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rejecting will immediately cancel this appointment and notify the plant parent.',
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
            _buildRecurringButtons()
          else
            _buildStandardButtons(),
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
              Icon(Icons.repeat_rounded, color: AppColors.coral, size: 20),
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
            'Choose to reject just this appointment or all recurring appointments in the series.',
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

  Widget _buildRecurringButtons() {
    return Column(
      children: [
        // Reject all recurring appointments (Primary destructive action)
        Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              colors: [AppColors.coral, AppColors.coral.withOpacity(0.8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.coral.withOpacity(0.3),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _isRejectLoading ? null : _handleRejectAll,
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
                _isRejectLoading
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
                          'Reject All Recurring Appointments',
                          style: TextStyle(
                            fontFamily: 'Outfit-Bold',
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
          ),
        ),
        // Reject just this appointment (Secondary destructive action)
        Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: 16),
          child: OutlinedButton(
            onPressed: _isRejectLoading ? null : _handleReject,
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 18),
              side: BorderSide(color: AppColors.coral, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child:
                _isRejectLoading
                    ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.coral,
                        ),
                      ),
                    )
                    : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_rounded,
                          size: 18,
                          color: AppColors.coral,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Reject Just This Appointment',
                          style: TextStyle(
                            fontFamily: 'Outfit-SemiBold',
                            fontSize: 15,
                            color: AppColors.coral,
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

  Widget _buildStandardButtons() {
    return Column(
      children: [
        // Reject button (Primary destructive action)
        Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              colors: [AppColors.coral, AppColors.coral.withOpacity(0.8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.coral.withOpacity(0.3),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _isRejectLoading ? null : _handleReject,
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
                _isRejectLoading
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
                        Icon(Icons.cancel_outlined, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Yes, Reject',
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
