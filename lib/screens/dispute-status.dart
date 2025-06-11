import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class DisputeStatus extends StatelessWidget {
  final String userType;

  final List<Map<String, dynamic>> parentDisputes = [
    {
      'disputeId': '#DIS001',
      'appointmentNo': '#12345',
      'title': 'Plant Care Issue',
      'reason':
          'The sitter did not water the plants as requested and some plants died.',
      'status': 'pending',
      'submittedDate': '01/06/2025',
      'sitterName': 'Sitter A',
      'parentName': 'John Doe',
      'images': 3,
    },
    {
      'disputeId': '#DIS002',
      'appointmentNo': '#67890',
      'title': 'Service Not Provided',
      'reason': 'The sitter did not show up for the scheduled appointment.',
      'status': 'resolved',
      'submittedDate': '28/05/2025',
      'sitterName': 'Sitter B',
      'parentName': 'Jane Smith',
      'images': 1,
    },
  ];

  final List<Map<String, dynamic>> sitterDisputes = [
    {
      'disputeId': '#DIS003',
      'appointmentNo': '#54321',
      'title': 'Property Damage',
      'reason': 'Plant pot was broken during the service.',
      'status': 'pending',
      'submittedDate': '25/05/2025',
      'sitterName': 'Current Sitter',
      'parentName': 'Alice Johnson',
      'images': 2,
      'response': null,
    },
    {
      'disputeId': '#DIS004',
      'appointmentNo': '#98765',
      'title': 'Late Arrival',
      'reason': 'The sitter arrived 2 hours late without prior notice.',
      'status': 'resolved',
      'submittedDate': '20/05/2025',
      'sitterName': 'Current Sitter',
      'parentName': 'Bob Wilson',
      'images': 0,
      'response':
          'I apologize for the delay. There was an emergency that I had to handle.',
      'resolutionNote':
          'Dispute resolved. Partial refund provided to the parent.',
    },
  ];

  DisputeStatus({super.key, required this.userType});

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'resolved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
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
    final bool isSitter = userType.toLowerCase().contains('sitter');
    final double screenWidth = MediaQuery.of(context).size.width;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
            side: BorderSide(color: AppColors.darkGreen),
          ),
          title: Text(
            isSitter ? 'Dispute Filed Against You' : 'Your Dispute Details',
            style: TextStyle(
              fontFamily: 'Unbounded-Bold',
              fontSize: 18,
              color: AppColors.darkGreen,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('Dispute ID:', dispute['disputeId']),
                _buildDetailRow('Appointment No:', dispute['appointmentNo']),
                _buildDetailRow('Title:', dispute['title']),
                if (isSitter)
                  _buildDetailRow('Filed by:', dispute['parentName'])
                else
                  _buildDetailRow('Sitter:', dispute['sitterName']),
                _buildDetailRow('Submitted:', dispute['submittedDate']),
                _buildDetailRow('Status:', _getStatusText(dispute['status'])),
                SizedBox(height: 10),
                Text(
                  isSitter ? 'Parent\'s Complaint:' : 'Reason:',
                  style: TextStyle(fontFamily: 'Outfit-Bold', fontSize: 14),
                ),
                SizedBox(height: 5),
                Text(
                  dispute['reason'],
                  style: TextStyle(fontFamily: 'Outfit', fontSize: 14),
                ),
                if (dispute['images'] > 0) ...[
                  SizedBox(height: 10),
                  Text(
                    'Attachments: ${dispute['images']} image(s)',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 14,
                      color: AppColors.primaryButton,
                    ),
                  ),
                ],
                if (isSitter && dispute['response'] != null) ...[
                  SizedBox(height: 15),
                  Text(
                    'Your Response:',
                    style: TextStyle(fontFamily: 'Outfit-Bold', fontSize: 14),
                  ),
                  SizedBox(height: 5),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: Text(
                      dispute['response'],
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 14),
                    ),
                  ),
                ],
                // Show resolution note if available
                if (dispute['resolutionNote'] != null) ...[
                  SizedBox(height: 15),
                  Text(
                    'Resolution:',
                    style: TextStyle(fontFamily: 'Outfit-Bold', fontSize: 14),
                  ),
                  SizedBox(height: 5),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green[200]!),
                    ),
                    child: Text(
                      dispute['resolutionNote'],
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 14),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            if (isSitter &&
                dispute['status'] == 'pending' &&
                dispute['response'] == null)
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _showResponseDialog(context, dispute);
                },
                child: Text(
                  'Respond',
                  style: TextStyle(
                    color: AppColors.primaryButton,
                    fontFamily: 'Outfit-Bold',
                  ),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Close',
                style: TextStyle(
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-Bold',
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showResponseDialog(BuildContext context, Map<String, dynamic> dispute) {
    final TextEditingController responseController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        final double screenWidth = MediaQuery.of(context).size.width;
        final double screenHeight = MediaQuery.of(context).size.height;
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
          ),
          title: Text(
            'Respond to Dispute',
            style: TextStyle(
              fontFamily: 'Unbounded-Bold',
              fontSize: 18,
              color: AppColors.darkGreen,
            ),
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Provide your response to this dispute:',
                  style: TextStyle(fontFamily: 'Outfit', fontSize: 14),
                ),
                SizedBox(height: 10),
                TextFormField(
                  controller: responseController,
                  maxLines: 4,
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
                      color: Colors.grey,
                    ),
                    errorStyle: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 12,
                      color: AppColors.coral,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      borderSide: BorderSide(color: AppColors.darkGreen),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      borderSide: BorderSide(color: AppColors.coral),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      borderSide: BorderSide(color: AppColors.coral),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.black54,
                  fontFamily: 'Outfit-Bold',
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryButton,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.02),
                ),
              ),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Your response has been submitted'),
                      backgroundColor: Colors.green[500],
                    ),
                  );
                }
              },
              child: Text(
                'Submit',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Outfit-Bold',
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(fontFamily: 'Outfit-Bold', fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontFamily: 'Outfit', fontSize: 14),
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
    final bool isSitter = userType.toLowerCase().contains('sitter');
    final displayedDisputes = isSitter ? sitterDisputes : parentDisputes;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: -15,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: screenWidth * 0.05,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: AppColors.darkGreen,
        title: Text(
          'Dispute Status',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body:
          displayedDisputes.isEmpty
              ? _buildEmptyState(screenWidth, screenHeight, isSitter)
              : _buildDisputesList(
                screenWidth,
                screenHeight,
                displayedDisputes,
                isSitter,
              ),
    );
  }

  Widget _buildEmptyState(
    double screenWidth,
    double screenHeight,
    bool isSitter,
  ) {
    return Padding(
      padding: EdgeInsets.all(screenWidth * 0.03),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isSitter ? 'Disputes Against You' : 'Your Dispute History',
            style: TextStyle(
              fontSize: 20,
              fontFamily: 'Unbounded-Bold',
              color: AppColors.darkGreen,
            ),
          ),
          SizedBox(height: screenHeight * 0.02),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.assignment_outlined,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: 20),
                  Text(
                    isSitter
                        ? 'No disputes filed against you'
                        : 'No disputes found',
                    style: const TextStyle(
                      fontSize: 18,
                      fontFamily: 'Outfit-Bold',
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    isSitter
                        ? 'No parents have filed disputes against your services. Keep up the great work!'
                        : 'You haven\'t submitted any disputes yet',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontFamily: 'Outfit',
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisputesList(
    double screenWidth,
    double screenHeight,
    List<Map<String, dynamic>> disputes,
    bool isSitter,
  ) {
    return Padding(
      padding: EdgeInsets.all(screenWidth * 0.03),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isSitter ? 'Disputes Against You' : 'Your Dispute History',
            style: TextStyle(
              fontSize: 20,
              fontFamily: 'Unbounded-Bold',
              color: AppColors.darkGreen,
            ),
          ),
          SizedBox(height: screenHeight * 0.02),
          Expanded(
            child: ListView.builder(
              itemCount: disputes.length,
              itemBuilder: (context, index) {
                var dispute = disputes[index];
                return Card(
                  margin: EdgeInsets.only(bottom: screenHeight * 0.015),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    side: BorderSide(
                      color: AppColors.darkGreen,
                      width: screenWidth * 0.002,
                    ),
                  ),
                  color: Colors.white,
                  child: Padding(
                    padding: EdgeInsets.all(screenWidth * 0.03),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Dispute ${dispute['disputeId']}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Outfit',
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  Text(
                                    dispute['title'],
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontFamily: 'Outfit-Bold',
                                      color: Colors.black,
                                    ),
                                  ),
                                  Text(
                                    'Appointment: ${dispute['appointmentNo']}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontFamily: 'Outfit',
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.03,
                                    vertical: screenHeight * 0.005,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(
                                      dispute['status'],
                                    ).withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.02,
                                    ),
                                    border: Border.all(
                                      color: _getStatusColor(dispute['status']),
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    _getStatusText(dispute['status']),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontFamily: 'Outfit-Bold',
                                      color: _getStatusColor(dispute['status']),
                                    ),
                                  ),
                                ),
                                // Show response indicator for sitters
                                if (isSitter &&
                                    dispute['status'] == 'pending') ...[
                                  SizedBox(height: 4),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: screenWidth * 0.02,
                                      vertical: screenHeight * 0.003,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          dispute['response'] != null
                                              ? Colors.blue[100]
                                              : Colors.orange[100],
                                      borderRadius: BorderRadius.circular(
                                        screenWidth * 0.015,
                                      ),
                                    ),
                                    child: Text(
                                      dispute['response'] != null
                                          ? 'RESPONDED'
                                          : 'RESPOND',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontFamily: 'Outfit-Bold',
                                        color:
                                            dispute['response'] != null
                                                ? Colors.blue[700]
                                                : Colors.orange[700],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: screenHeight * 0.01),

                        // Parent/Sitter and Date Info
                        Row(
                          children: [
                            Icon(
                              Icons.person_outline,
                              color: Colors.grey,
                              size: 16,
                            ),
                            SizedBox(width: screenWidth * 0.02),
                            Text(
                              isSitter
                                  ? 'Filed by: ${dispute['parentName']}'
                                  : dispute['sitterName'],
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: 'Outfit',
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(width: screenWidth * 0.04),
                            Icon(
                              Icons.calendar_today_outlined,
                              color: Colors.grey,
                              size: 16,
                            ),
                            SizedBox(width: screenWidth * 0.02),
                            Text(
                              dispute['submittedDate'],
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: 'Outfit',
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: screenHeight * 0.01),

                        // Reason Preview
                        Text(
                          dispute['reason'].length > 80
                              ? '${dispute['reason'].substring(0, 80)}...'
                              : dispute['reason'],
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Outfit',
                            color: Colors.grey[700],
                          ),
                        ),

                        if (dispute['images'] > 0) ...[
                          SizedBox(height: screenHeight * 0.01),
                          Row(
                            children: [
                              Icon(
                                Icons.attach_file,
                                color: Colors.grey,
                                size: 16,
                              ),
                              SizedBox(width: screenWidth * 0.02),
                              Text(
                                '${dispute['images']} attachment(s)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontFamily: 'Outfit',
                                  color: AppColors.primaryButton,
                                ),
                              ),
                            ],
                          ),
                        ],

                        SizedBox(height: screenHeight * 0.015),
                        Divider(),
                        SizedBox(height: screenHeight * 0.01),

                        // Action Buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // For sitters, show respond button if pending and no response yet
                            if (isSitter &&
                                dispute['status'] == 'pending' &&
                                dispute['response'] == null)
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryButton,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.06,
                                    vertical: screenHeight * 0.008,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.02,
                                    ),
                                  ),
                                ),
                                onPressed:
                                    () => _showResponseDialog(context, dispute),
                                child: Text(
                                  'RESPOND',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontFamily: 'Outfit-Medium',
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            else
                              SizedBox.shrink(),

                            OutlinedButton(
                              onPressed:
                                  () => _showDisputeDetails(context, dispute),
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  horizontal: screenWidth * 0.06,
                                  vertical: screenHeight * 0.008,
                                ),
                                side: BorderSide(color: AppColors.darkGreen),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.02,
                                  ),
                                ),
                              ),
                              child: Text(
                                'VIEW DETAILS',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Outfit-Medium',
                                  color: AppColors.darkGreen,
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
          ),
        ],
      ),
    );
  }
}
