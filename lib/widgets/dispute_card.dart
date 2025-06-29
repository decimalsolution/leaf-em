import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/dispute_utils.dart';

class DisputeCard extends StatelessWidget {
  final Map<String, dynamic> dispute;
  final double screenWidth;
  final double screenHeight;
  final VoidCallback onViewDetails;
  final VoidCallback? onRespond;
  final String userId;

  const DisputeCard({
    super.key,
    required this.dispute,
    required this.screenWidth,
    required this.screenHeight,
    required this.onViewDetails,
    this.onRespond,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    final status = DisputeUtils.getDisputeField(dispute, 'status');
    final response = DisputeUtils.getDisputeField(dispute, 'response');
    final imagesCount = DisputeUtils.getImagesCount(dispute);

    final againstId =
        dispute['against']?['id']?.toString() ??
        dispute['against']?['_id']?.toString();
    final isAgainstMe = userId == againstId;

    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.015),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header - Icon, Title and Status in one row
            _buildHeader(status),
            SizedBox(height: 12),

            // Quick info row
            _buildQuickInfo(imagesCount),
            SizedBox(height: 12),

            // Brief reason
            _buildReason(),

            // Response indicator for sitters (compact)
            if (isAgainstMe && status == 'pending') ...[
              SizedBox(height: 10),
              _buildResponseIndicator(response),
            ],

            SizedBox(height: 16),

            // Action Buttons - more compact
            _buildActionButtons(status, response),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String status) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: DisputeUtils.getStatusColor(status).withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.gavel_rounded,
            color: DisputeUtils.getStatusColor(status),
            size: 18,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DisputeUtils.getDisputeField(dispute, 'title'),
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 2),
              Text(
                '${DisputeUtils.getDisputeField(dispute, 'appointmentNo')} • ${DisputeUtils.getDisputeField(dispute, 'submittedDate')}',
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Outfit-Medium',
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 8),
        // Status Badge
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: DisputeUtils.getStatusColor(status).withOpacity(0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: DisputeUtils.getStatusColor(status).withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Text(
            DisputeUtils.getStatusText(status),
            style: TextStyle(
              fontSize: 10,
              fontFamily: 'Outfit-Bold',
              color: DisputeUtils.getStatusColor(status),
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickInfo(int imagesCount) {
    final againstId =
        dispute['against']?['id']?.toString() ??
        dispute['against']?['_id']?.toString();
    final isAgainstMe = userId == againstId;
    return Row(
      children: [
        Icon(
          Icons.person_outline_rounded,
          color: AppColors.mediumGreen,
          size: 14,
        ),
        SizedBox(width: 6),
        Text(
          isAgainstMe
              ? DisputeUtils.getDisputeField(dispute, 'raisedBy')
              : DisputeUtils.getDisputeField(dispute, 'against'),
          style: TextStyle(
            fontSize: 13,
            fontFamily: 'Outfit-Medium',
            color: AppColors.darkGreen,
          ),
        ),
        if (imagesCount > 0) ...[
          SizedBox(width: 12),
          Icon(
            Icons.attach_file_rounded,
            color: AppColors.primaryButton,
            size: 14,
          ),
          SizedBox(width: 4),
          Text(
            '$imagesCount',
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Outfit-Medium',
              color: AppColors.primaryButton,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildReason() {
    final reason = DisputeUtils.getDisputeField(dispute, 'reason');
    return Text(
      reason.length > 80 ? '${reason.substring(0, 80)}...' : reason,
      style: TextStyle(
        fontSize: 13,
        fontFamily: 'Outfit',
        color: Colors.grey[700],
        height: 1.3,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildResponseIndicator(String response) {
    final hasResponse = response.isNotEmpty;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color:
            hasResponse
                ? AppColors.lightGreen.withOpacity(0.15)
                : AppColors.coral.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasResponse
                ? Icons.check_circle_outline_rounded
                : Icons.access_time_rounded,
            size: 12,
            color: hasResponse ? AppColors.darkGreen : AppColors.coral,
          ),
          SizedBox(width: 4),
          Text(
            hasResponse ? 'Responded' : 'Response needed',
            style: TextStyle(
              fontSize: 10,
              fontFamily: 'Outfit-Bold',
              color: hasResponse ? AppColors.darkGreen : AppColors.coral,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(String status, String response) {
    final againstId =
        dispute['against']?['id']?.toString() ??
        dispute['against']?['_id']?.toString();
    final isAgainstMe = userId == againstId;

    return Row(
      children: [
        if (isAgainstMe && status == 'pending' && response.isEmpty) ...[
          Expanded(
            child: Container(
              height: 40,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryButton,
                  foregroundColor: Colors.white,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: onRespond,
                child: Text(
                  'RESPOND',
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'Outfit-Bold',
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 10),
        ],
        Expanded(
          child: Container(
            height: 40,
            child: OutlinedButton(
              onPressed: onViewDetails,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.darkGreen,
                side: BorderSide(color: AppColors.darkGreen, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'VIEW DETAILS',
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Outfit-Bold',
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
