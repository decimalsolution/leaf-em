import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_file/open_file.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:leaf_em/utils/global_variables.dart';

class PDFService {
  static Future<String?> generateAppointmentPDF(
    Map<String, dynamic> data,
  ) async {
    try {
      final pdf = pw.Document();

      // Load images
      final ByteData iconBytes = await rootBundle.load(
        'assets/images/icon.png',
      );
      final Uint8List iconImageData = iconBytes.buffer.asUint8List();
      final iconImage = pw.MemoryImage(iconImageData);

      final ByteData profileBytes = await rootBundle.load(
        'assets/images/profile.png',
      );
      final Uint8List profileImageData = profileBytes.buffer.asUint8List();
      final profileImage = pw.MemoryImage(profileImageData);

      // Load checkout images if available
      List<pw.MemoryImage> checkoutImages = [];
      final checkoutImagesData = data['checkoutImages'] ?? [];
      if (checkoutImagesData.isNotEmpty) {
        for (var image in checkoutImagesData) {
          try {
            final imageDetails = image['image_details'];
            final baseUrlWithoutApi = data['apiBaseUrl'].toString().replaceAll(
              '/api',
              '',
            );
            final imageUrl = '$baseUrlWithoutApi${imageDetails['link']}';

            final response = await http.get(Uri.parse(imageUrl));
            if (response.statusCode == 200) {
              final imageBytes = response.bodyBytes;
              checkoutImages.add(pw.MemoryImage(imageBytes));
            }
          } catch (e) {
            print('Error loading checkout image: $e');
          }
        }
      }

      // Load Material Icons
      final ByteData calendarBytes = await rootBundle.load(
        'assets/icons/calendar.png',
      );
      final Uint8List calendarImageData = calendarBytes.buffer.asUint8List();
      final calendarImage = pw.MemoryImage(calendarImageData);

      final ByteData clockBytes = await rootBundle.load(
        'assets/icons/clock.png',
      );
      final Uint8List clockImageData = clockBytes.buffer.asUint8List();
      final clockImage = pw.MemoryImage(clockImageData);

      final ByteData locationBytes = await rootBundle.load(
        'assets/icons/location.png',
      );
      final Uint8List locationImageData = locationBytes.buffer.asUint8List();
      final locationImage = pw.MemoryImage(locationImageData);

      // Load the custom fonts
      final outfitRegular = await rootBundle.load(
        "assets/fonts/Outfit-Regular.ttf",
      );
      final outfitMedium = await rootBundle.load(
        "assets/fonts/Outfit-Medium.ttf",
      );
      final outfitBold = await rootBundle.load("assets/fonts/Outfit-Bold.ttf");
      final unboundedMedium = await rootBundle.load(
        "assets/fonts/Unbounded-Medium.ttf",
      );

      final ttfRegular = pw.Font.ttf(outfitRegular.buffer.asByteData());
      final ttfMedium = pw.Font.ttf(outfitMedium.buffer.asByteData());
      final ttfBold = pw.Font.ttf(outfitBold.buffer.asByteData());
      final ttfUnbounded = pw.Font.ttf(unboundedMedium.buffer.asByteData());

      // Set default font theme
      final theme = pw.ThemeData.withFont(base: ttfRegular, bold: ttfBold);

      // Extract appointment data
      final plantSitter = data['plantSitter'] ?? {};
      final plantParent = data['plantParent'] ?? {};
      final services = data['services'] ?? [];
      final totals = data['totals'] ?? {};
      final fees = data['fees'] ?? {};
      final equipments = data['equipments'] ?? [];
      final customEquipments =
          data['customChemicalEquipment'] ??
          data['appointmentSlot']?['customChemicalEquipment'] ??
          [];
      final address = data['address'] ?? {};
      final plants = data['plants'] ?? [];

      final appointmentDate =
          data['schedule']?['startDate'] != null
              ? DateFormat(
                'MMM d, yyyy',
              ).format(DateTime.parse(data['schedule']['startDate']).toLocal())
              : '';
      final appointmentTime =
          (data['schedule']?['startDate'] != null &&
                  data['schedule']?['endDate'] != null)
              ? "${DateFormat('h:mm a').format(DateTime.parse(data['schedule']['startDate']).toLocal())} - ${DateFormat('h:mm a').format(DateTime.parse(data['schedule']['endDate']).toLocal())}"
              : '';

      // Format address
      final formattedAddress = [
        address['streetAddress'],
        address['apartmentNo'],
        address['city'],
        address['state'],
        address['zipCode'],
      ].where((e) => e != null && e.toString().isNotEmpty).join(', ');

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          theme: theme,
          build: (pw.Context context) {
            return [
              pw.Padding(
                padding: const pw.EdgeInsets.all(24),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // Header with Logo and Title
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Row(
                          children: [
                            pw.Container(
                              width: 40,
                              height: 40,
                              child: pw.Image(iconImage),
                            ),
                            pw.SizedBox(width: 12),
                            pw.Text(
                              "Leaf'Em",
                              style: pw.TextStyle(
                                font: ttfUnbounded,
                                fontSize: 28,
                                color: PdfColor.fromHex('2E7D32'),
                              ),
                            ),
                          ],
                        ),
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.end,
                          children: [
                            pw.Text(
                              'Appointment Receipt',
                              style: pw.TextStyle(
                                font: ttfMedium,
                                fontSize: 16,
                              ),
                            ),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              'ID: ${data['id'] ?? 'N/A'}',
                              style: pw.TextStyle(
                                font: ttfRegular,
                                fontSize: 12,
                                color: PdfColor.fromHex('757575'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 40),

                    // Status Banner
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 20,
                      ),
                      decoration: pw.BoxDecoration(
                        color: PdfColor.fromHex('E8F5E9'),
                        borderRadius: pw.BorderRadius.circular(12),
                      ),
                      child: pw.Row(
                        mainAxisSize: pw.MainAxisSize.min,
                        children: [
                          pw.Container(
                            width: 24,
                            height: 24,
                            decoration: pw.BoxDecoration(
                              color: PdfColor.fromHex('4CAF50'),
                              shape: pw.BoxShape.circle,
                            ),
                            child: pw.Center(
                              child: pw.Text(
                                '✓',
                                style: pw.TextStyle(
                                  color: PdfColor.fromHex('FFFFFF'),
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                          pw.SizedBox(width: 12),
                          pw.Text(
                            'Appointment Details',
                            style: pw.TextStyle(
                              font: ttfMedium,
                              fontSize: 16,
                              color: PdfColor.fromHex('2E7D32'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    pw.SizedBox(height: 30),

                    // Plant Parent Section
                    _buildSection('Plant Parent', [
                      pw.Row(
                        children: [
                          pw.Container(
                            width: 50,
                            height: 50,
                            child: pw.Image(profileImage),
                          ),
                          pw.SizedBox(width: 15),
                          pw.Expanded(
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(
                                  '${plantParent['firstName'] ?? ''} ${plantParent['lastName'] ?? ''}',
                                  style: pw.TextStyle(
                                    font: ttfMedium,
                                    fontSize: 16,
                                  ),
                                ),
                                if (plantParent['email'] != null) ...[
                                  pw.SizedBox(height: 4),
                                  pw.Text(
                                    plantParent['email'],
                                    style: pw.TextStyle(
                                      font: ttfRegular,
                                      fontSize: 12,
                                      color: PdfColor.fromHex('757575'),
                                    ),
                                  ),
                                ],
                                if (plantParent['phone'] != null) ...[
                                  pw.SizedBox(height: 4),
                                  pw.Text(
                                    plantParent['phone'],
                                    style: pw.TextStyle(
                                      font: ttfRegular,
                                      fontSize: 12,
                                      color: PdfColor.fromHex('757575'),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ]),

                    pw.SizedBox(height: 25),

                    // Plant Sitter Section
                    _buildSection('Plant Sitter', [
                      pw.Row(
                        children: [
                          pw.Container(
                            width: 50,
                            height: 50,
                            child: pw.Image(profileImage),
                          ),
                          pw.SizedBox(width: 15),
                          pw.Expanded(
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(
                                  '${plantSitter['firstName'] ?? ''} ${plantSitter['lastName'] ?? ''}',
                                  style: pw.TextStyle(
                                    font: ttfMedium,
                                    fontSize: 16,
                                  ),
                                ),
                                if (plantSitter['email'] != null) ...[
                                  pw.SizedBox(height: 4),
                                  pw.Text(
                                    plantSitter['email'],
                                    style: pw.TextStyle(
                                      font: ttfRegular,
                                      fontSize: 12,
                                      color: PdfColor.fromHex('757575'),
                                    ),
                                  ),
                                ],
                                if (plantSitter['phone'] != null) ...[
                                  pw.SizedBox(height: 4),
                                  pw.Text(
                                    plantSitter['phone'],
                                    style: pw.TextStyle(
                                      font: ttfRegular,
                                      fontSize: 12,
                                      color: PdfColor.fromHex('757575'),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ]),

                    pw.SizedBox(height: 25),

                    // Schedule & Location Section
                    _buildSection('Schedule & Location', [
                      _buildDetailRowWithIcon(
                        calendarImage,
                        'Date',
                        appointmentDate,
                        ttfRegular,
                        ttfMedium,
                      ),
                      _buildDetailRowWithIcon(
                        clockImage,
                        'Time',
                        appointmentTime,
                        ttfRegular,
                        ttfMedium,
                      ),
                      _buildDetailRowWithIcon(
                        locationImage,
                        'Location',
                        formattedAddress,
                        ttfRegular,
                        ttfMedium,
                      ),
                    ]),
                    pw.SizedBox(height: 25),

                    // Plants Section
                    if (plants.isNotEmpty)
                      _buildSection('Selected Plants', [
                        ...plants.map((plant) {
                          final plantData = plant['plant'] ?? {};
                          return pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(vertical: 4),
                            child: pw.Row(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Container(
                                  width: 4,
                                  height: 4,
                                  margin: const pw.EdgeInsets.only(top: 6),
                                  decoration: pw.BoxDecoration(
                                    color: PdfColor.fromHex('4CAF50'),
                                    shape: pw.BoxShape.circle,
                                  ),
                                ),
                                pw.SizedBox(width: 8),
                                pw.Expanded(
                                  child: pw.Column(
                                    crossAxisAlignment:
                                        pw.CrossAxisAlignment.start,
                                    children: [
                                      pw.Text(
                                        plantData['name'] ?? 'Unnamed Plant',
                                        style: pw.TextStyle(font: ttfMedium),
                                      ),
                                      if (plantData['summary']?['locationLabel'] !=
                                          null)
                                        pw.Text(
                                          plantData['summary']['locationLabel'],
                                          style: pw.TextStyle(
                                            font: ttfRegular,
                                            fontSize: 11,
                                            color: PdfColor.fromHex('757575'),
                                          ),
                                        ),
                                      if (plantData['summary']?['categoryLabel'] !=
                                          null)
                                        pw.Text(
                                          plantData['summary']['categoryLabel'],
                                          style: pw.TextStyle(
                                            font: ttfRegular,
                                            fontSize: 11,
                                            color: PdfColor.fromHex('2E7D32'),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ]),
                    pw.SizedBox(height: 25),

                    // Equipment Section
                    if (equipments.isNotEmpty || customEquipments.isNotEmpty)
                      _buildSection('Equipment & Chemicals', [
                        ...equipments.map(
                          (equipment) => _buildEquipmentRow(
                            equipment['label'] ?? equipment.toString(),
                            false,
                            ttfRegular,
                            ttfMedium,
                          ),
                        ),
                        if (customEquipments.isNotEmpty) ...[
                          pw.SizedBox(height: 8),
                          ...customEquipments.map(
                            (equipment) => _buildEquipmentRow(
                              equipment.toString(),
                              true,
                              ttfRegular,
                              ttfMedium,
                            ),
                          ),
                        ],
                      ]),
                    pw.SizedBox(height: 25),

                    // Services Section with Categories
                    if (services.isNotEmpty)
                      _buildSection(
                        'Services Provided',
                        _buildGroupedServices(services, ttfRegular, ttfMedium),
                      ),
                    pw.SizedBox(height: 25),

                    // Payment Summary Section
                    pw.Container(
                      padding: const pw.EdgeInsets.all(20),
                      decoration: pw.BoxDecoration(
                        color: PdfColor.fromHex('F5F5F5'),
                        borderRadius: pw.BorderRadius.circular(12),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'Payment Summary',
                            style: pw.TextStyle(
                              font: ttfMedium,
                              fontSize: 16,
                              color: PdfColor.fromHex('2E7D32'),
                            ),
                          ),
                          pw.SizedBox(height: 15),
                          ..._buildGroupedPaymentItems(
                            services,
                            ttfRegular,
                            ttfMedium,
                          ),
                          pw.Divider(color: PdfColor.fromHex('E0E0E0')),
                          _buildPaymentRow(
                            'Subtotal',
                            (totals['subTotal'] ?? 0).toStringAsFixed(2),
                            ttfRegular,
                          ),
                          _buildPaymentRow(
                            'Platform Fee',
                            (fees['platformFee'] ?? 0).toStringAsFixed(2),
                            ttfRegular,
                          ),
                          pw.SizedBox(height: 12),
                          pw.Divider(color: PdfColor.fromHex('E0E0E0')),
                          pw.SizedBox(height: 12),
                          _buildPaymentRow(
                            'Total Amount',
                            (totals['total'] ?? 0).toStringAsFixed(2),
                            ttfBold,
                            isTotal: true,
                          ),
                        ],
                      ),
                    ),

                    // Service Photos Section
                    if (checkoutImages.isNotEmpty) ...[
                      pw.SizedBox(height: 40),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(vertical: 8),
                            child: pw.Text(
                              'Service Photos',
                              style: pw.TextStyle(
                                fontSize: 16,
                                color: PdfColor.fromHex('2E7D32'),
                              ),
                            ),
                          ),
                          pw.Container(
                            width: double.infinity,
                            decoration: pw.BoxDecoration(
                              border: pw.Border.all(
                                color: PdfColor.fromHex('E0E0E0'),
                                width: 1,
                              ),
                              borderRadius: pw.BorderRadius.circular(12),
                            ),
                            padding: const pw.EdgeInsets.all(16),
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(
                                  'Photos taken during service completion:',
                                  style: pw.TextStyle(
                                    font: ttfRegular,
                                    fontSize: 12,
                                    color: PdfColor.fromHex('757575'),
                                  ),
                                ),
                                pw.SizedBox(height: 16),
                                pw.GridView(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 1,
                                  children:
                                      checkoutImages.map((image) {
                                        return pw.Container(
                                          decoration: pw.BoxDecoration(
                                            border: pw.Border.all(
                                              color: PdfColor.fromHex('E0E0E0'),
                                              width: 1,
                                            ),
                                            borderRadius: pw
                                                .BorderRadius.circular(8),
                                          ),
                                          child: pw.ClipRRect(
                                            verticalRadius: 8,
                                            horizontalRadius: 8,
                                            child: pw.Image(
                                              image,
                                              fit: pw.BoxFit.cover,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],

                    // Footer
                    pw.SizedBox(height: 40),
                    pw.Center(
                      child: pw.Column(
                        children: [
                          pw.Container(
                            width: 40,
                            height: 40,
                            child: pw.Image(iconImage),
                          ),
                          pw.SizedBox(height: 12),
                          pw.Text(
                            "Thank you for choosing Leaf'Em",
                            style: pw.TextStyle(
                              font: ttfMedium,
                              fontSize: 14,
                              color: PdfColor.fromHex('2E7D32'),
                            ),
                          ),
                          pw.SizedBox(height: 8),
                          pw.Text(
                            'Generated on ${DateFormat('MMM d, yyyy').format(DateTime.now())}',
                            style: pw.TextStyle(
                              font: ttfRegular,
                              fontSize: 12,
                              color: PdfColor.fromHex('757575'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ];
          },
        ),
      );

      // Save the PDF file
      final String path = await _getFilePath();
      final File file = File(path);
      await file.writeAsBytes(await pdf.save());

      // Return the file path
      return path;
    } catch (e) {
      print('Error generating PDF: $e');
      return null;
    }
  }

  static pw.Widget _buildSection(String title, List<pw.Widget> children) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 8),
          child: pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 16,
              color: PdfColor.fromHex('2E7D32'),
            ),
          ),
        ),
        pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColor.fromHex('E0E0E0'), width: 1),
            borderRadius: pw.BorderRadius.circular(12),
          ),
          padding: const pw.EdgeInsets.all(16),
          child: pw.Column(children: children),
        ),
      ],
    );
  }

  static pw.Widget _buildDetailRow(
    String icon,
    String label,
    String value,
    pw.Font regular,
    pw.Font medium,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: 20,
            height: 20,
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('E8F5E9'),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Center(
              child: pw.Text(
                icon,
                style: pw.TextStyle(
                  font: regular,
                  color: PdfColor.fromHex('2E7D32'),
                  fontSize: 14,
                ),
              ),
            ),
          ),
          pw.SizedBox(width: 8),
          pw.SizedBox(
            width: 80,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                font: regular,
                color: PdfColor.fromHex('757575'),
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                font: medium,
                color: PdfColor.fromHex('000000'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildDetailRowWithIcon(
    pw.ImageProvider icon,
    String label,
    String value,
    pw.Font regular,
    pw.Font medium,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: 20,
            height: 20,
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('E8F5E9'),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Padding(
              padding: const pw.EdgeInsets.all(4),
              child: pw.Image(icon),
            ),
          ),
          pw.SizedBox(width: 8),
          pw.SizedBox(
            width: 80,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                font: regular,
                color: PdfColor.fromHex('757575'),
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                font: medium,
                color: PdfColor.fromHex('000000'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildEquipmentRow(
    String name,
    bool isCustom,
    pw.Font regular,
    pw.Font medium,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        children: [
          pw.Container(
            width: 4,
            height: 4,
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('4CAF50'),
              shape: pw.BoxShape.circle,
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Expanded(child: pw.Text(name, style: pw.TextStyle(font: regular))),
          if (isCustom)
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 2,
              ),
              margin: const pw.EdgeInsets.only(right: 8),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('FFE0D6'), // Light coral color
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Text(
                'Custom',
                style: pw.TextStyle(
                  font: medium,
                  fontSize: 10,
                  color: PdfColor.fromHex('FF7043'),
                ),
              ),
            ),
          pw.Text(
            'Included',
            style: pw.TextStyle(
              font: regular,
              fontSize: 12,
              color: PdfColor.fromHex('757575'),
            ),
          ),
        ],
      ),
    );
  }

  static List<pw.Widget> _buildGroupedServices(
    List<dynamic> services,
    pw.Font regular,
    pw.Font medium,
  ) {
    Map<String, List<dynamic>> groupedServices = {};
    for (var service in services) {
      String groupKey = service['constantDetail']?['value'] ?? 'Other';
      if (!groupedServices.containsKey(groupKey)) {
        groupedServices[groupKey] = [];
      }
      groupedServices[groupKey]!.add(service);
    }

    List<pw.Widget> widgets = [];
    groupedServices.forEach((groupKey, groupServices) {
      if (groupKey != 'Other') {
        widgets.add(
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            margin: const pw.EdgeInsets.only(bottom: 8),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('E8F5E9'),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            alignment:
                pw.Alignment.centerLeft, // Add this line for left alignment
            child: pw.Text(
              _capitalizeWords(groupKey),
              style: pw.TextStyle(
                font: medium,
                fontSize: 12,
                color: PdfColor.fromHex('2E7D32'),
              ),
            ),
          ),
        );
      }

      for (var service in groupServices) {
        widgets.add(
          pw.Padding(
            padding: pw.EdgeInsets.only(
              left: groupKey != 'Other' ? 16 : 0,
              bottom: 4,
            ),
            child: pw.Row(
              children: [
                pw.Container(
                  width: 4,
                  height: 4,
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('BDBDBD'),
                    shape: pw.BoxShape.circle,
                  ),
                ),
                pw.SizedBox(width: 8),
                pw.Expanded(
                  child: pw.Text(
                    _getServiceDisplayText(service),
                    style: pw.TextStyle(
                      font: regular,
                      fontSize: 13,
                      color: PdfColor.fromHex('212121'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    });

    return widgets;
  }

  static List<pw.Widget> _buildGroupedPaymentItems(
    List<dynamic> services,
    pw.Font regular,
    pw.Font medium,
  ) {
    Map<String, List<dynamic>> groupedServices = {};
    for (var service in services) {
      String groupKey = service['constantDetail']?['value'] ?? 'Other';
      if (!groupedServices.containsKey(groupKey)) {
        groupedServices[groupKey] = [];
      }
      groupedServices[groupKey]!.add(service);
    }

    List<pw.Widget> widgets = [];
    groupedServices.forEach((groupKey, groupServices) {
      if (groupKey != 'Other') {
        widgets.add(
          _buildPaymentRow(
            _capitalizeWords(groupKey),
            '',
            medium,
            isGroupHeader: true,
          ),
        );
      }

      for (var service in groupServices) {
        widgets.add(
          _buildPaymentRow(
            _getServiceDisplayText(service, groupKey != 'Other'),
            service['total']?.toString() ?? '0',
            regular,
            isIndented: groupKey != 'Other',
          ),
        );
      }
    });

    return widgets;
  }

  static pw.Widget _buildPaymentRow(
    String label,
    String amount,
    pw.Font font, {
    bool isTotal = false,
    bool isGroupHeader = false,
    bool isIndented = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            child: pw.Text(
              isIndented ? '  $label' : label,
              style: pw.TextStyle(
                font: font,
                fontSize: isTotal ? 16 : 14,
                color:
                    isGroupHeader
                        ? PdfColor.fromHex('2E7D32')
                        : isTotal
                        ? PdfColor.fromHex('2E7D32')
                        : PdfColor.fromHex('000000'),
              ),
            ),
          ),
          if (amount.isNotEmpty)
            pw.Text(
              '\$${double.parse(amount).toStringAsFixed(2)}',
              style: pw.TextStyle(
                font: font,
                fontSize: isTotal ? 16 : 14,
                color:
                    isTotal
                        ? PdfColor.fromHex('2E7D32')
                        : PdfColor.fromHex('000000'),
              ),
            ),
        ],
      ),
    );
  }

  static String _getServiceDisplayText(
    Map<String, dynamic> service, [
    bool isIndented = false,
  ]) {
    String serviceType =
        service['constantDetail']?['name']?.toLowerCase() ?? '';
    String serviceName = _capitalizeWords(service['label'] ?? '');
    String? unit = service['unit'];

    if (serviceType.contains('plant') || serviceType.contains('square-feet')) {
      if (unit != null && unit.isNotEmpty) {
        return '$serviceName ($unit)';
      }
      return serviceName;
    } else {
      int quantity = service['quantity'] ?? 0;
      if (unit != null && unit.isNotEmpty) {
        return '$serviceName (${quantity} $unit)';
      }
      return '$serviceName (${quantity})';
    }
  }

  static String _capitalizeWords(String text) {
    if (text.isEmpty) return text;
    return text
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        })
        .join(' ');
  }

  static Future<String> _getFilePath() async {
    final output = await getTemporaryDirectory();
    final String fileName =
        'appointment_${DateTime.now().millisecondsSinceEpoch}.pdf';
    return '${output.path}/$fileName';
  }
}
