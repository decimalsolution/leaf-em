import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/services/appointment_share_service.dart';

class CompletedAppointmentActionsWidget extends StatefulWidget {
  final Map<String, dynamic>? appointmentData;
  final List<dynamic>? checkoutImages;

  const CompletedAppointmentActionsWidget({
    super.key,
    required this.appointmentData,
    this.checkoutImages,
  });

  @override
  State<CompletedAppointmentActionsWidget> createState() =>
      _CompletedAppointmentActionsWidgetState();
}

class _CompletedAppointmentActionsWidgetState
    extends State<CompletedAppointmentActionsWidget> {
  bool _isGeneratingPdf = false;
  bool _isSharing = false;

  void _setGeneratingPdfState(bool isLoading) {
    if (mounted) {
      setState(() {
        _isGeneratingPdf = isLoading;
      });
    }
  }

  void _setSharingState(bool isLoading) {
    if (mounted) {
      setState(() {
        _isSharing = isLoading;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(child: _buildShareButton(screenHeight)),
          SizedBox(width: screenWidth * 0.03),
          Expanded(child: _buildDownloadButton(screenHeight)),
        ],
      ),
    );
  }

  Widget _buildShareButton(double screenHeight) {
    return OutlinedButton(
      onPressed:
          _isSharing
              ? null
              : () => AppointmentShareService.shareAppointmentDetails(
                context,
                widget.appointmentData,
                widget.checkoutImages,
                _setSharingState,
              ),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: AppColors.darkGreen),
        padding: EdgeInsets.symmetric(vertical: screenHeight * 0.015),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: _isSharing ? _buildSharingContent() : _buildShareContent(),
    );
  }

  Widget _buildDownloadButton(double screenHeight) {
    return ElevatedButton(
      onPressed:
          _isGeneratingPdf
              ? null
              : () => AppointmentShareService.downloadAppointmentDetails(
                context,
                widget.appointmentData,
                widget.checkoutImages,
                _setGeneratingPdfState,
              ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryButton,
        padding: EdgeInsets.symmetric(vertical: screenHeight * 0.015),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child:
          _isGeneratingPdf
              ? _buildGeneratingContent()
              : _buildDownloadContent(),
    );
  }

  Widget _buildSharingContent() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.darkGreen),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'SHARING...',
          style: TextStyle(
            color: AppColors.darkGreen,
            fontFamily: 'Outfit-Medium',
          ),
        ),
      ],
    );
  }

  Widget _buildShareContent() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.share_outlined, color: AppColors.darkGreen),
        const SizedBox(width: 8),
        Text(
          'SHARE',
          style: TextStyle(
            color: AppColors.darkGreen,
            fontFamily: 'Outfit-Medium',
          ),
        ),
      ],
    );
  }

  Widget _buildGeneratingContent() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
        SizedBox(width: 8),
        Text(
          'GENERATING...',
          style: TextStyle(color: Colors.white, fontFamily: 'Outfit-Medium'),
        ),
      ],
    );
  }

  Widget _buildDownloadContent() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.download_outlined, color: Colors.white),
        SizedBox(width: 8),
        Text(
          'DOWNLOAD',
          style: TextStyle(color: Colors.white, fontFamily: 'Outfit-Medium'),
        ),
      ],
    );
  }
}
