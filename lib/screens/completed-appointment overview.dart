import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/widgets/image_gallery_modal.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/services/pdf_service.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_file/open_file.dart';
import 'package:leaf_em/utils/map_navigation_utils.dart';

class CompletedAppointmentOverview extends StatefulWidget {
  final String appointmentId;
  final String userType;
  const CompletedAppointmentOverview({
    super.key,
    required this.appointmentId,
    this.userType = 'plant_parent',
  });

  @override
  State<CompletedAppointmentOverview> createState() =>
      _CompletedAppointmentOverviewState();
}

class _CompletedAppointmentOverviewState
    extends State<CompletedAppointmentOverview> {
  Map<String, dynamic>? _appointmentData;
  List<dynamic>? _checkoutImages;
  bool _isLoading = true;
  bool _isGeneratingPdf = false; // Add this line
  bool _isSharing = false; // Add this line
  String? _error;
  LatLng? _currentLatLng;
  String? _currentAddress;

  @override
  void initState() {
    super.initState();
    _fetchAppointment();
  }

  Future<void> _fetchAppointment() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await AppointmentService().fetchAppointmentById(
        widget.appointmentId,
        userType: widget.userType,
      );

      // Fetch checkout images
      final checkoutImagesResult = await AppointmentService()
          .fetchCheckoutImages(widget.appointmentId);

      if (result['success'] == true && result['data'] != null) {
        final data = result['data'];

        final address = data['address'];
        bool hasLatLng =
            address != null &&
            address['coordinates'] != null &&
            address['coordinates']['lat'] != null &&
            address['coordinates']['lng'] != null;
        LatLng? latLng;
        String? formattedAddress;
        if (hasLatLng) {
          latLng = LatLng(
            (address['coordinates']['lat'] as num).toDouble(),
            (address['coordinates']['lng'] as num).toDouble(),
          );
          formattedAddress =
              (address['streetAddress'] ?? '') +
              (address['apartmentNo'] != null &&
                      address['apartmentNo'].toString().isNotEmpty
                  ? ' ' + address['apartmentNo'].toString()
                  : '') +
              ', ' +
              (address['city'] ?? '') +
              ', ' +
              (address['state'] ?? '');
        }
        setState(() {
          _appointmentData = data;
          _checkoutImages =
              checkoutImagesResult['success'] == true
                  ? checkoutImagesResult['data']
                  : null;
          _currentLatLng = latLng;
          _currentAddress =
              formattedAddress ?? address?['fullAddress'] ?? 'No Address';
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = result['message'] ?? 'Unknown error';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFFAFAFA),
        appBar: _buildAppBar(screenWidth),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: const Color(0xFFFAFAFA),
        appBar: _buildAppBar(screenWidth),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text(
                'Error loading appointment details',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Outfit-SemiBold',
                  color: Colors.red[600],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                style: const TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit',
                  color: Colors.black54,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final data = _appointmentData;
    final services = data?['services'] ?? [];
    final fees = data?['fees'] ?? {};
    final totals = data?['totals'] ?? {};
    final equipments = data?['equipments'] ?? [];
    final plantSitter = data?['plantSitter'] ?? {};
    final appointmentDate =
        data?['schedule']?['startDate'] != null
            ? DateFormat(
              'MMM d, yyyy',
            ).format(DateTime.parse(data!['schedule']['startDate']))
            : '';
    final appointmentTime =
        (data?['schedule']?['startDate'] != null &&
                data?['schedule']?['endDate'] != null)
            ? "${DateFormat('h:mm a').format(DateTime.parse(data!['schedule']['startDate']))} - ${DateFormat('h:mm a').format(DateTime.parse(data['schedule']['endDate']))}"
            : '';

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: _buildAppBar(screenWidth),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(screenWidth * 0.04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Location Section
              _buildLocationSection(screenWidth, screenHeight),

              SizedBox(height: screenHeight * 0.024),

              // Appointment Summary Section
              _buildAppointmentSummarySection(
                data,
                appointmentDate,
                appointmentTime,
                services,
                fees,
                totals,
                plantSitter,
                screenWidth,
                screenHeight,
              ),

              SizedBox(height: screenHeight * 0.024),

              // Equipment Section
              _buildEquipmentSection(equipments, screenWidth, screenHeight),

              SizedBox(height: screenHeight * 0.024),

              // Checkout Images Section
              if (_checkoutImages != null && _checkoutImages!.isNotEmpty) ...[
                _buildCheckoutImagesSection(screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.024),
              ],

              // Action Buttons Section
              _buildActionButtonsSection(data, screenWidth, screenHeight),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(double screenWidth) {
    return AppBar(
      titleSpacing: 0,
      leading: Container(
        margin: const EdgeInsets.only(left: 8),
        child: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: AppColors.darkGreen,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      title: Text(
        'Completed Appointment',
        style: TextStyle(
          fontSize: 18,
          fontFamily: 'Unbounded-Medium',
          color: AppColors.darkGreen,
        ),
      ),
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.black12,
    );
  }

  Widget _buildLocationSection(double screenWidth, double screenHeight) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.mediumGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.location_on_outlined,
                color: AppColors.mediumGreen,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Service Location',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Unbounded-Medium',
                color: AppColors.darkGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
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
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Column(
              children: [
                Container(
                  height: screenHeight * 0.18,
                  width: double.infinity,
                  child:
                      _currentLatLng == null
                          ? Container(
                            color: Colors.grey[100],
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          )
                          : GestureDetector(
                            onTap: () async {
                              if (_currentLatLng != null) {
                                await MapNavigationUtils.openGoogleMaps(
                                  _currentLatLng!.latitude,
                                  _currentLatLng!.longitude,
                                  label: _currentAddress,
                                );
                              }
                            },
                            child: GoogleMap(
                              initialCameraPosition: CameraPosition(
                                target: _currentLatLng!,
                                zoom: 15,
                              ),
                              markers: {
                                Marker(
                                  markerId: const MarkerId('currentLocation'),
                                  position: _currentLatLng!,
                                ),
                              },
                              onTap: (LatLng position) async {
                                // Open Google Maps with the tapped coordinates
                                await MapNavigationUtils.openGoogleMaps(
                                  position.latitude,
                                  position.longitude,
                                  label: _currentAddress,
                                );
                              },
                              zoomControlsEnabled: false,
                              myLocationButtonEnabled: false,
                              liteModeEnabled: true,
                            ),
                          ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _currentAddress != null &&
                            _currentAddress!.trim().isNotEmpty
                        ? _currentAddress!
                        : 'No Address',
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                      fontFamily: 'Outfit',
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAppointmentSummarySection(
    Map<String, dynamic>? data,
    String appointmentDate,
    String appointmentTime,
    List<dynamic> services,
    Map<String, dynamic> fees,
    Map<String, dynamic> totals,
    Map<String, dynamic> plantSitter,
    double screenWidth,
    double screenHeight,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.mediumGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.receipt_long_outlined,
                color: AppColors.mediumGreen,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Appointment Summary',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Unbounded-Medium',
                color: AppColors.darkGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date and Time Section
              Row(
                children: [
                  Expanded(
                    child: _buildInfoItem(
                      Icons.calendar_today_outlined,
                      'Date',
                      appointmentDate,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildInfoItem(
                      Icons.access_time_outlined,
                      'Time',
                      appointmentTime,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Plant Sitter Info
              if (plantSitter.isNotEmpty) ...[
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.mediumGreen, AppColors.lightGreen],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 24,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${plantSitter['firstName'] ?? ''} ${plantSitter['lastName'] ?? ''}',
                            style: const TextStyle(
                              fontFamily: 'Outfit-SemiBold',
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Plant Sitter',
                            style: TextStyle(
                              fontSize: 12,
                              fontFamily: 'Outfit',
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],

              // Services Section
              if (services.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(
                      Icons.eco_outlined,
                      size: 18,
                      color: AppColors.mediumGreen,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Services Provided',
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Outfit-SemiBold',
                        color: AppColors.mediumGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...services.map<Widget>(
                  (service) => Container(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            service['label'] ?? '',
                            style: const TextStyle(
                              fontSize: 13,
                              fontFamily: 'Outfit',
                              color: Colors.black87,
                              height: 1.3,
                            ),
                          ),
                        ),
                        Text(
                          '\$${(service['total'] ?? 0).toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontFamily: 'Outfit-Medium',
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 16),
                  height: 1,
                  color: Colors.grey[200],
                ),
              ],

              // Payment Summary
              _buildPaymentItem(
                'Subtotal',
                (totals['subTotal'] ?? 0).toStringAsFixed(2),
              ),
              const SizedBox(height: 8),
              _buildPaymentItem(
                'Platform Service Fee',
                (fees['platformFee'] ?? 0).toStringAsFixed(2),
              ),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 16),
                height: 1.5,
                color: Colors.grey[300],
              ),
              _buildPaymentItem(
                'Total Amount',
                (totals['total'] ?? 0).toStringAsFixed(2),
                isBold: true,
                isTotal: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'Outfit',
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontFamily: 'Outfit-Medium',
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentItem(
    String title,
    String amount, {
    bool isBold = false,
    bool isTotal = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              title,
              style: TextStyle(
                fontSize: isTotal ? 16 : 14,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
                fontFamily: isTotal ? 'Outfit-SemiBold' : 'Outfit',
                color: isTotal ? AppColors.darkGreen : Colors.black87,
              ),
            ),
          ),
          Text(
            "\$${amount}",
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
              fontFamily: isTotal ? 'Outfit-SemiBold' : 'Outfit',
              color: isTotal ? AppColors.darkGreen : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtonsSection(
    Map<String, dynamic>? data,
    double screenWidth,
    double screenHeight,
  ) {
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
          Expanded(
            child: OutlinedButton(
              onPressed:
                  _isSharing ? null : () => _shareAppointmentDetails(data),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.darkGreen),
                padding: EdgeInsets.symmetric(vertical: screenHeight * 0.015),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child:
                  _isSharing
                      ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.darkGreen,
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'SHARING...',
                            style: TextStyle(
                              color: AppColors.darkGreen,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                        ],
                      )
                      : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.share_outlined,
                            color: AppColors.darkGreen,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'SHARE',
                            style: TextStyle(
                              color: AppColors.darkGreen,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                        ],
                      ),
            ),
          ),
          SizedBox(width: screenWidth * 0.03),
          Expanded(
            child: ElevatedButton(
              onPressed:
                  _isGeneratingPdf
                      ? null
                      : () => _downloadAppointmentDetails(data),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryButton,
                padding: EdgeInsets.symmetric(vertical: screenHeight * 0.015),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child:
                  _isGeneratingPdf
                      ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'GENERATING...',
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                        ],
                      )
                      : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.download_outlined, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            'DOWNLOAD',
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'Outfit-Medium',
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

  void _shareAppointmentDetails(Map<String, dynamic>? data) async {
    try {
      if (data == null) return;

      setState(() {
        _isSharing = true;
      });

      // Add checkout images and API base URL to the data
      final Map<String, dynamic> pdfData = {
        ...data,
        'checkoutImages': _checkoutImages,
        'apiBaseUrl': apiBaseUrl,
      };

      // Generate the PDF file path
      final String? pdfPath = await PDFService.generateAppointmentPDF(pdfData);

      if (pdfPath != null && mounted) {
        // Share the PDF file
        try {
          final file = XFile(pdfPath);
          await Share.shareXFiles(
            [file],
            subject: "Leaf'Em - Appointment Summary",
            text:
                "Here is your appointment summary from Leaf'Em for Appointment ID: ${data["_id"] ?? data["id"]}",
          );
        } catch (shareError) {
          print('Error sharing file: $shareError');
          // Fallback to clipboard if sharing fails
          final plantSitter = data['plantSitter'] ?? {};
          final services = data['services'] ?? [];
          final totals = data['totals'] ?? {};
          final appointmentDate =
              data['schedule']?['startDate'] != null
                  ? DateFormat(
                    'MMM d, yyyy',
                  ).format(DateTime.parse(data['schedule']['startDate']))
                  : '';
          final appointmentTime =
              (data['schedule']?['startDate'] != null &&
                      data['schedule']?['endDate'] != null)
                  ? "${DateFormat('h:mm a').format(DateTime.parse(data['schedule']['startDate']))} - ${DateFormat('h:mm a').format(DateTime.parse(data['schedule']['endDate']))}"
                  : '';

          String shareText = '''
🌱 Leaf'Em - Completed Appointment Summary

📅 Date: $appointmentDate
🕐 Time: $appointmentTime
👨‍🌾 Plant Sitter: ${plantSitter['firstName'] ?? ''} ${plantSitter['lastName'] ?? ''}

🌿 Services Provided:
${services.map((service) => '• ${service['label']} - \$${(service['total'] ?? 0).toStringAsFixed(2)}').join('\n')}

💰 Total Amount: \$${(totals['total'] ?? 0).toStringAsFixed(2)}

Thank you for using Leaf'Em! 🌱
          ''';

          await Clipboard.setData(ClipboardData(text: shareText));
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Appointment details copied to clipboard!'),
                backgroundColor: AppColors.mediumGreen,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      }
    } catch (e) {
      print('Error in _shareAppointmentDetails: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error sharing appointment details'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSharing = false;
        });
      }
    }
  }

  void _downloadAppointmentDetails(Map<String, dynamic>? data) async {
    try {
      if (data == null) return;

      setState(() {
        _isGeneratingPdf = true;
      });

      // Add checkout images and API base URL to the data
      final Map<String, dynamic> pdfData = {
        ...data,
        'checkoutImages': _checkoutImages,
        'apiBaseUrl': apiBaseUrl,
      };

      final String? pdfPath = await PDFService.generateAppointmentPDF(pdfData);

      if (pdfPath != null && mounted) {
        // Open the generated PDF file
        await OpenFile.open(pdfPath);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('PDF generated successfully!'),
            backgroundColor: AppColors.mediumGreen,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      print(e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error generating PDF'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGeneratingPdf = false;
        });
      }
    }
  }

  Widget _buildCheckoutImagesSection(double screenWidth, double screenHeight) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.mediumGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.photo_library_outlined,
                color: AppColors.mediumGreen,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Service Photos',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Unbounded-Medium',
                color: AppColors.darkGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Photos taken during service completion:',
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit',
                  color: Colors.grey[600],
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: screenWidth * 0.02,
                  mainAxisSpacing: screenWidth * 0.02,
                  childAspectRatio: 1.0,
                ),
                itemCount: _checkoutImages!.length,
                itemBuilder: (context, index) {
                  final image = _checkoutImages![index];
                  final imageDetails = image['image_details'];
                  final baseUrlWithoutApi = apiBaseUrl.replaceAll('/api', '');
                  final imageUrl = '$baseUrlWithoutApi${imageDetails['link']}';

                  return GestureDetector(
                    onTap: () {
                      showImageGallery(
                        context: context,
                        images: _checkoutImages!.cast<Map<String, dynamic>>(),
                        baseUrl: apiBaseUrl.replaceAll('/api', ''),
                        initialIndex: index,
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.withOpacity(0.2)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          children: [
                            Hero(
                              tag: 'image_$index',
                              child: Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                                loadingBuilder: (
                                  context,
                                  child,
                                  loadingProgress,
                                ) {
                                  if (loadingProgress == null) return child;
                                  return Container(
                                    color: Colors.grey[100],
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            width: 30,
                                            height: 30,
                                            child: CircularProgressIndicator(
                                              value:
                                                  loadingProgress
                                                              .expectedTotalBytes !=
                                                          null
                                                      ? loadingProgress
                                                              .cumulativeBytesLoaded /
                                                          loadingProgress
                                                              .expectedTotalBytes!
                                                      : null,
                                              strokeWidth: 2,
                                              color: AppColors.mediumGreen,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          const Text(
                                            'Loading...',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                              fontFamily: 'Outfit',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey[100],
                                    child: const Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.error_outline,
                                            color: Colors.grey,
                                            size: 30,
                                          ),
                                          SizedBox(height: 8),
                                          Text(
                                            'Error loading image',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                              fontFamily: 'Outfit',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            // Overlay with zoom icon
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.zoom_in,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEquipmentSection(
    List<dynamic> equipments,
    double screenWidth,
    double screenHeight,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.mediumGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.build_outlined,
                color: AppColors.mediumGreen,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Equipment Used',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Unbounded-Medium',
                color: AppColors.darkGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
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
          child:
              equipments.isEmpty
                  ? _buildEmptyEquipmentState()
                  : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Equipment and tools used during the service:',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Outfit',
                          color: Colors.grey[600],
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...equipments.asMap().entries.map((entry) {
                        final equipment = entry.value;
                        final isLast = entry.key == equipments.length - 1;
                        return _buildEquipmentItem(
                          equipment['label'] ?? '',
                          isLast,
                        );
                      }),
                    ],
                  ),
        ),
      ],
    );
  }

  Widget _buildEmptyEquipmentState() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(50),
          ),
          child: Icon(
            Icons.check_circle_outline,
            size: 32,
            color: Colors.green[600],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'No Additional Equipment Needed',
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'Outfit-SemiBold',
            color: AppColors.darkGreen,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Your plant sitter used only basic tools for this service.',
          style: TextStyle(
            fontSize: 14,
            fontFamily: 'Outfit',
            color: Colors.grey[600],
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildEquipmentItem(String equipmentName, bool isLast) {
    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.lightGreen.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.build_outlined,
              size: 16,
              color: AppColors.mediumGreen,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              equipmentName,
              style: const TextStyle(
                fontSize: 15,
                fontFamily: 'Outfit-Medium',
                color: Colors.black87,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
