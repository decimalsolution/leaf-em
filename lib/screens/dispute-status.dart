import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/screens/dispute-details.dart';
import 'package:leaf_em/services/dispute_service.dart';

class DisputeStatus extends StatefulWidget {
  final String userType;

  DisputeStatus({super.key, required this.userType});

  @override
  _DisputeStatusState createState() => _DisputeStatusState();
}

class _DisputeStatusState extends State<DisputeStatus> {
  final DisputeService _disputeService = DisputeService();
  List<Map<String, dynamic>> disputes = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchDisputes();
  }

  Future<void> _fetchDisputes() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await _disputeService.fetchDisputes();

      // Print the API response for debugging
      print('=== DISPUTES API RESPONSE ===');
      print('Success: ${result['success']}');
      print('Message: ${result['message']}');
      print('Data: ${result['data']}');
      print('Raw response: $result');
      print('==============================');

      if (result['success'] == true) {
        final data = result['data'];
        if (data is Map && data['disputes'] is List) {
          final disputesList = data['disputes'] as List;
          setState(() {
            disputes = List<Map<String, dynamic>>.from(disputesList);
            isLoading = false;
          });

          // Print individual disputes for detailed inspection
          print('=== INDIVIDUAL DISPUTES ===');
          for (int i = 0; i < disputes.length; i++) {
            print('Dispute $i: ${disputes[i]}');
          }
          print('===========================');
        } else {
          setState(() {
            disputes = [];
            isLoading = false;
            errorMessage =
                'Invalid data format received - expected disputes array';
          });
        }
      } else {
        setState(() {
          disputes = [];
          isLoading = false;
          errorMessage = result['message'] ?? 'Failed to fetch disputes';
        });
      }
    } catch (e) {
      print('=== ERROR FETCHING DISPUTES ===');
      print('Error: $e');
      print('===============================');

      setState(() {
        disputes = [];
        isLoading = false;
        errorMessage = 'An error occurred: $e';
      });
    }
  }

  // Helper methods to handle API field mapping
  String _getDisputeField(
    Map<String, dynamic> dispute,
    String field, [
    String defaultValue = '',
  ]) {
    // Map fields based on actual API response structure
    switch (field) {
      case 'disputeId':
        final id = dispute['id']?.toString();
        if (id != null && id.length > 6) {
          return '#${id.substring(id.length - 6)}';
        }
        return id != null ? '#$id' : defaultValue;
      case 'appointmentNo':
        // Get appointment ID from nested appointment object
        final appointment = dispute['appointment'];
        if (appointment is Map) {
          final appointmentId = appointment['id']?.toString();
          if (appointmentId != null && appointmentId.length > 6) {
            return '#${appointmentId.substring(appointmentId.length - 6)}';
          }
          return appointmentId != null ? '#$appointmentId' : '#N/A';
        }
        return defaultValue;
      case 'title':
        return dispute['title']?.toString() ?? defaultValue;
      case 'reason':
        return dispute['description']?.toString() ?? defaultValue;
      case 'status':
        return dispute['status']?.toString() ?? defaultValue;
      case 'submittedDate':
        final createdAt = dispute['createdAt']?.toString();
        if (createdAt != null) {
          try {
            final dateTime = DateTime.parse(createdAt);
            return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year}';
          } catch (e) {
            return createdAt;
          }
        }
        return defaultValue;
      case 'sitterName':
        // Get sitter name from 'against' field (person the dispute is against)
        final against = dispute['against'];
        if (against is Map) {
          return against['fullName']?.toString() ??
              '${against['firstName'] ?? ''} ${against['lastName'] ?? ''}'
                  .trim();
        }
        return defaultValue;
      case 'parentName':
        // Get parent name from 'raisedBy' field (person who raised the dispute)
        final raisedBy = dispute['raisedBy'];
        if (raisedBy is Map) {
          return raisedBy['fullName']?.toString() ??
              '${raisedBy['firstName'] ?? ''} ${raisedBy['lastName'] ?? ''}'
                  .trim();
        }
        return defaultValue;
      case 'response':
        // This would be a separate field if available
        return dispute['response']?.toString() ?? '';
      case 'resolutionNote':
        return dispute['resolutionNote']?.toString() ??
            dispute['resolution']?.toString() ??
            '';
      case 'category':
        return dispute['category']?.toString() ?? defaultValue;
      case 'priority':
        return dispute['priority']?.toString() ?? defaultValue;
      default:
        return dispute[field]?.toString() ?? defaultValue;
    }
  }

  int _getImagesCount(Map<String, dynamic> dispute) {
    final images = dispute['images'] ?? [];
    if (images is List) return images.length;
    if (images is int) return images;
    return 0;
  }

  // Determine if the current user is the one who raised the dispute or if it's against them
  bool _isDisputeRaisedByCurrentUser(Map<String, dynamic> dispute) {
    // For now, we'll determine this based on userType
    // If userType is sitter, they are likely viewing disputes against them
    // If userType is parent, they are likely viewing disputes they raised
    final bool isSitter = widget.userType.toLowerCase().contains('sitter');

    // You might need to compare with actual user ID from auth service
    // For now, using the userType as an indicator
    return !isSitter; // Parents typically raise disputes, sitters have disputes against them
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.coral;
      case 'resolved':
        return AppColors.darkGreen;
      case 'rejected':
        return AppColors.primaryButton;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'PENDING';
      case 'resolved':
        return 'RESOLVED';
      case 'rejected':
        return 'REJECTED';
      default:
        return 'UNKNOWN';
    }
  }

  void _showDisputeDetails(BuildContext context, Map<String, dynamic> dispute) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => DisputeDetails(
              disputeId: dispute['id'],
              userType: widget.userType,
            ),
      ),
    );
  }

  void _showDisputeDetailsOld(
    BuildContext context,
    Map<String, dynamic> dispute,
  ) {
    final bool isSitter = widget.userType.toLowerCase().contains('sitter');

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
              maxWidth: MediaQuery.of(context).size.width * 0.9,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with gradient
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.darkGreen, AppColors.mediumGreen],
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.gavel_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          isSitter
                              ? 'Dispute Filed Against You'
                              : 'Your Dispute Details',
                          style: TextStyle(
                            fontFamily: 'Outfit-Bold',
                            fontSize: 20,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Content
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDetailRow('Dispute ID:', dispute['disputeId']),
                        _buildDetailRow(
                          'Appointment No:',
                          dispute['appointmentNo'],
                        ),
                        _buildDetailRow('Title:', dispute['title']),
                        if (isSitter)
                          _buildDetailRow('Filed by:', dispute['parentName'])
                        else
                          _buildDetailRow('Sitter:', dispute['sitterName']),
                        _buildDetailRow('Submitted:', dispute['submittedDate']),
                        _buildDetailRow(
                          'Status:',
                          _getStatusText(dispute['status']),
                        ),

                        SizedBox(height: 16),
                        Text(
                          isSitter ? 'Parent\'s Complaint:' : 'Reason:',
                          style: TextStyle(
                            fontFamily: 'Outfit-Bold',
                            fontSize: 16,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.cream,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey[200]!),
                          ),
                          child: Text(
                            dispute['reason'],
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 14,
                              color: Colors.grey[700],
                              height: 1.5,
                            ),
                          ),
                        ),

                        if (dispute['images'] > 0) ...[
                          SizedBox(height: 16),
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.primaryButton.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.attach_file_rounded,
                                  color: AppColors.primaryButton,
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Attachments: ${dispute['images']} image(s)',
                                  style: TextStyle(
                                    fontFamily: 'Outfit-Medium',
                                    fontSize: 14,
                                    color: AppColors.primaryButton,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        if (isSitter && dispute['response'] != null) ...[
                          SizedBox(height: 20),
                          Text(
                            'Your Response:',
                            style: TextStyle(
                              fontFamily: 'Outfit-Bold',
                              fontSize: 16,
                              color: AppColors.darkGreen,
                            ),
                          ),
                          SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.lightGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.lightGreen.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              dispute['response'],
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 14,
                                color: AppColors.darkGreen,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],

                        if (dispute['resolutionNote'] != null) ...[
                          SizedBox(height: 20),
                          Text(
                            'Resolution:',
                            style: TextStyle(
                              fontFamily: 'Outfit-Bold',
                              fontSize: 16,
                              color: AppColors.darkGreen,
                            ),
                          ),
                          SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.darkGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.darkGreen.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              dispute['resolutionNote'],
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 14,
                                color: AppColors.darkGreen,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                // Action buttons
                Container(
                  padding: EdgeInsets.all(24),
                  child: Row(
                    children: [
                      if (isSitter &&
                          _getDisputeField(dispute, 'status') == 'pending' &&
                          _getDisputeField(dispute, 'response').isEmpty) ...[
                        Expanded(
                          child: Container(
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryButton,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {
                                Navigator.of(context).pop();
                                _showResponseDialog(context, dispute);
                              },
                              child: Text(
                                'Respond',
                                style: TextStyle(
                                  fontFamily: 'Outfit-Bold',
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Container(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.darkGreen,
                              side: BorderSide(color: AppColors.darkGreen),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Close',
                              style: TextStyle(
                                fontFamily: 'Outfit-Bold',
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showResponseDialog(BuildContext context, Map<String, dynamic> dispute) {
    final TextEditingController responseController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primaryButton, AppColors.coral],
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.reply_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      SizedBox(width: 16),
                      Text(
                        'Respond to Dispute',
                        style: TextStyle(
                          fontFamily: 'Outfit-Bold',
                          fontSize: 20,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                // Content
                Flexible(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Provide your response to this dispute:',
                            style: TextStyle(
                              fontFamily: 'Outfit-Medium',
                              fontSize: 16,
                              color: AppColors.darkGreen,
                            ),
                          ),
                          SizedBox(height: 16),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey[300]!),
                            ),
                            child: TextFormField(
                              controller: responseController,
                              maxLines: 5,
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 14,
                                color: Colors.black,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Response cannot be empty';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                hintText: 'Enter your response...',
                                hintStyle: TextStyle(
                                  fontFamily: 'Outfit',
                                  fontSize: 14,
                                  color: Colors.grey[500],
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.all(16),
                                errorStyle: TextStyle(
                                  fontFamily: 'Outfit',
                                  fontSize: 12,
                                  color: AppColors.coral,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 24),
                          // Action buttons
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 48,
                                  child: OutlinedButton(
                                    onPressed:
                                        () => Navigator.of(context).pop(),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.grey[600],
                                      side: BorderSide(
                                        color: Colors.grey[300]!,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Text(
                                      'Cancel',
                                      style: TextStyle(
                                        fontFamily: 'Outfit-Bold',
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: Container(
                                  height: 48,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryButton,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () {
                                      if (formKey.currentState!.validate()) {
                                        Navigator.of(context).pop();
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Your response has been submitted',
                                              style: TextStyle(
                                                fontFamily: 'Outfit-Medium',
                                              ),
                                            ),
                                            backgroundColor:
                                                AppColors.darkGreen,
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    child: Text(
                                      'Submit',
                                      style: TextStyle(
                                        fontFamily: 'Outfit-Bold',
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Outfit-Bold',
                fontSize: 14,
                color: AppColors.darkGreen,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final bool isSitter = widget.userType.toLowerCase().contains('sitter');

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.darkGreen,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, size: 20, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Dispute Status',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontFamily: 'Unbounded-Bold',
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: _fetchDisputes,
          ),
        ],
      ),
      body: _buildBody(screenWidth, screenHeight, isSitter),
    );
  }

  Widget _buildBody(double screenWidth, double screenHeight, bool isSitter) {
    if (isLoading) {
      return _buildLoadingState();
    }

    if (errorMessage != null) {
      return _buildErrorState(screenWidth, screenHeight, isSitter);
    }

    if (disputes.isEmpty) {
      return _buildEmptyState(screenWidth, screenHeight, isSitter);
    }

    return _buildDisputesList(screenWidth, screenHeight, disputes, isSitter);
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.darkGreen),
          ),
          SizedBox(height: 16),
          Text(
            'Loading disputes...',
            style: TextStyle(
              fontFamily: 'Outfit-Medium',
              fontSize: 16,
              color: AppColors.darkGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(
    double screenWidth,
    double screenHeight,
    bool isSitter,
  ) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: screenHeight * 0.1),
            Container(
              width: screenWidth * 0.3,
              height: screenWidth * 0.3,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.coral.withOpacity(0.1),
              ),
              child: Icon(
                Icons.error_outline,
                size: screenWidth * 0.15,
                color: AppColors.coral,
              ),
            ),
            SizedBox(height: screenHeight * 0.03),
            Text(
              'Error Loading Disputes',
              style: TextStyle(
                fontSize: 24,
                fontFamily: 'Outfit-Bold',
                color: AppColors.darkGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: screenHeight * 0.015),
            Container(
              constraints: BoxConstraints(maxWidth: screenWidth * 0.8),
              child: Text(
                errorMessage ?? 'An unknown error occurred',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit',
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.04),
            Container(
              width: double.infinity,
              height: 48,
              margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.1),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryButton,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _fetchDisputes,
                child: Text(
                  'Retry',
                  style: TextStyle(fontFamily: 'Outfit-Bold', fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    double screenWidth,
    double screenHeight,
    bool isSitter,
  ) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
              child: Text(
                isSitter ? 'Disputes Against You' : 'Your Dispute History',
                style: TextStyle(
                  fontSize: 24,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.05),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Beautiful circular background
                  Container(
                    width: screenWidth * 0.6,
                    height: screenWidth * 0.6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.lightGreen.withOpacity(0.1),
                          AppColors.mediumGreen.withOpacity(0.05),
                        ],
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: screenWidth * 0.4,
                        height: screenWidth * 0.4,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.darkGreen.withOpacity(0.1),
                              blurRadius: 20,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.assignment_outlined,
                          size: screenWidth * 0.15,
                          color: AppColors.mediumGreen,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  Text(
                    isSitter ? 'No Disputes Filed' : 'No Disputes Found',
                    style: TextStyle(
                      fontSize: 26,
                      fontFamily: 'Outfit-Bold',
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  Container(
                    constraints: BoxConstraints(maxWidth: screenWidth * 0.8),
                    child: Text(
                      isSitter
                          ? 'No parents have filed disputes against your services. Keep up the great work!'
                          : 'You haven\'t submitted any disputes yet. If you encounter any issues with your appointments, you can file a dispute here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit',
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDisputesList(
    double screenWidth,
    double screenHeight,
    List<Map<String, dynamic>> disputes,
    bool isSitter,
  ) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
              child: Text(
                isSitter ? 'Disputes Against You' : 'Your Dispute History',
                style: TextStyle(
                  fontSize: 24,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: disputes.length,
              itemBuilder: (context, index) {
                var dispute = disputes[index];

                // Print dispute data for debugging
                print('=== RENDERING DISPUTE $index ===');
                print('Raw dispute data: $dispute');
                print('Dispute ID: ${_getDisputeField(dispute, 'disputeId')}');
                print(
                  'Appointment No: ${_getDisputeField(dispute, 'appointmentNo')}',
                );
                print('Title: ${_getDisputeField(dispute, 'title')}');
                print('Status: ${_getDisputeField(dispute, 'status')}');
                print('Reason: ${_getDisputeField(dispute, 'reason')}');
                print(
                  'Submitted Date: ${_getDisputeField(dispute, 'submittedDate')}',
                );
                print(
                  'Parent Name: ${_getDisputeField(dispute, 'parentName')}',
                );
                print(
                  'Sitter Name: ${_getDisputeField(dispute, 'sitterName')}',
                );
                print('Images count: ${_getImagesCount(dispute)}');
                print('Category: ${_getDisputeField(dispute, 'category')}');
                print('Priority: ${_getDisputeField(dispute, 'priority')}');
                print('Is sitter view: $isSitter');
                print('==============================');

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
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: _getStatusColor(
                                  _getDisputeField(dispute, 'status'),
                                ).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.gavel_rounded,
                                color: _getStatusColor(
                                  _getDisputeField(dispute, 'status'),
                                ),
                                size: 18,
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _getDisputeField(dispute, 'title'),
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
                                    '${_getDisputeField(dispute, 'appointmentNo')} • ${_getDisputeField(dispute, 'submittedDate')}',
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
                              padding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(
                                  _getDisputeField(dispute, 'status'),
                                ).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: _getStatusColor(
                                    _getDisputeField(dispute, 'status'),
                                  ).withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                _getStatusText(
                                  _getDisputeField(dispute, 'status'),
                                ),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontFamily: 'Outfit-Bold',
                                  color: _getStatusColor(
                                    _getDisputeField(dispute, 'status'),
                                  ),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),

                        // Quick info row
                        Row(
                          children: [
                            Icon(
                              Icons.person_outline_rounded,
                              color: AppColors.mediumGreen,
                              size: 14,
                            ),
                            SizedBox(width: 6),
                            Text(
                              isSitter
                                  ? _getDisputeField(dispute, 'parentName')
                                  : _getDisputeField(dispute, 'sitterName'),
                              style: TextStyle(
                                fontSize: 13,
                                fontFamily: 'Outfit-Medium',
                                color: AppColors.darkGreen,
                              ),
                            ),
                            if (_getImagesCount(dispute) > 0) ...[
                              SizedBox(width: 12),
                              Icon(
                                Icons.attach_file_rounded,
                                color: AppColors.primaryButton,
                                size: 14,
                              ),
                              SizedBox(width: 4),
                              Text(
                                '${_getImagesCount(dispute)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontFamily: 'Outfit-Medium',
                                  color: AppColors.primaryButton,
                                ),
                              ),
                            ],
                          ],
                        ),
                        SizedBox(height: 12),

                        // Brief reason
                        Text(
                          _getDisputeField(dispute, 'reason').length > 80
                              ? '${_getDisputeField(dispute, 'reason').substring(0, 80)}...'
                              : _getDisputeField(dispute, 'reason'),
                          style: TextStyle(
                            fontSize: 13,
                            fontFamily: 'Outfit',
                            color: Colors.grey[700],
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        // Response indicator for sitters (compact)
                        if (isSitter &&
                            _getDisputeField(dispute, 'status') ==
                                'pending') ...[
                          SizedBox(height: 10),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  _getDisputeField(
                                        dispute,
                                        'response',
                                      ).isNotEmpty
                                      ? AppColors.lightGreen.withOpacity(0.15)
                                      : AppColors.coral.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _getDisputeField(
                                        dispute,
                                        'response',
                                      ).isNotEmpty
                                      ? Icons.check_circle_outline_rounded
                                      : Icons.access_time_rounded,
                                  size: 12,
                                  color:
                                      _getDisputeField(
                                            dispute,
                                            'response',
                                          ).isNotEmpty
                                          ? AppColors.darkGreen
                                          : AppColors.coral,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  _getDisputeField(
                                        dispute,
                                        'response',
                                      ).isNotEmpty
                                      ? 'Responded'
                                      : 'Response needed',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontFamily: 'Outfit-Bold',
                                    color:
                                        _getDisputeField(
                                              dispute,
                                              'response',
                                            ).isNotEmpty
                                            ? AppColors.darkGreen
                                            : AppColors.coral,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        SizedBox(height: 16),

                        // Action Buttons - more compact
                        Row(
                          children: [
                            if (isSitter &&
                                _getDisputeField(dispute, 'status') ==
                                    'pending' &&
                                _getDisputeField(
                                  dispute,
                                  'response',
                                ).isEmpty) ...[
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
                                    onPressed:
                                        () => _showResponseDialog(
                                          context,
                                          dispute,
                                        ),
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
                                  onPressed:
                                      () =>
                                          _showDisputeDetails(context, dispute),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.darkGreen,
                                    side: BorderSide(
                                      color: AppColors.darkGreen,
                                      width: 1.5,
                                    ),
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
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
