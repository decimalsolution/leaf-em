import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';

class PDFService {
  static Future<void> generateAppointmentPDF(
    Map<String, dynamic> appointmentData,
  ) async {
    final pdf = pw.Document();

    // Load the custom font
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

    final ttfRegular = pw.Font.ttf(outfitRegular);
    final ttfMedium = pw.Font.ttf(outfitMedium);
    final ttfBold = pw.Font.ttf(outfitBold);
    final ttfUnbounded = pw.Font.ttf(unboundedMedium);

    // Set default font theme
    final theme = pw.ThemeData.withFont(base: ttfRegular, bold: ttfBold);

    // Extract appointment data
    final plantSitter = appointmentData['plantSitter'] ?? {};
    final services = appointmentData['services'] ?? [];
    final totals = appointmentData['totals'] ?? {};
    final fees = appointmentData['fees'] ?? {};
    final equipments = appointmentData['equipments'] ?? [];

    final appointmentDate =
        appointmentData['schedule']?['startDate'] != null
            ? DateFormat(
              'MMM d, yyyy',
            ).format(DateTime.parse(appointmentData['schedule']['startDate']))
            : '';
    final appointmentTime =
        (appointmentData['schedule']?['startDate'] != null &&
                appointmentData['schedule']?['endDate'] != null)
            ? "${DateFormat('h:mm a').format(DateTime.parse(appointmentData['schedule']['startDate']))} - ${DateFormat('h:mm a').format(DateTime.parse(appointmentData['schedule']['endDate']))}"
            : '';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: theme, // Add the theme here
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header with Logo and Title
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'LeafEm',
                    style: pw.TextStyle(
                      font: ttfUnbounded,
                      fontSize: 28,
                      color: PdfColor.fromHex('2E7D32'),
                    ),
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Appointment Receipt',
                        style: pw.TextStyle(font: ttfMedium, fontSize: 16),
                      ),
                      pw.Text(
                        'ID: ${appointmentData['id'] ?? 'N/A'}',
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
              pw.SizedBox(height: 30),

              // Appointment Details Section
              _buildSection('Appointment Details', [
                _buildDetailRow('Date', appointmentDate, ttfRegular, ttfMedium),
                _buildDetailRow('Time', appointmentTime, ttfRegular, ttfMedium),
                _buildDetailRow(
                  'Status',
                  'Completed',
                  ttfRegular,
                  ttfMedium,
                  statusColor: PdfColor.fromHex('4CAF50'),
                ),
              ]),
              pw.SizedBox(height: 20),

              // Plant Sitter Section
              _buildSection('Plant Sitter', [
                _buildDetailRow(
                  'Name',
                  '${plantSitter['firstName'] ?? ''} ${plantSitter['lastName'] ?? ''}',
                  ttfRegular,
                  ttfMedium,
                ),
                if (plantSitter['email'] != null)
                  _buildDetailRow(
                    'Email',
                    plantSitter['email'],
                    ttfRegular,
                    ttfMedium,
                  ),
              ]),
              pw.SizedBox(height: 20),

              // Services Section
              if (services.isNotEmpty)
                _buildSection(
                  'Services Provided',
                  services.map<pw.Widget>((service) {
                    return _buildServiceRow(
                      service['label'] ?? '',
                      service['quantity']?.toString() ?? '1',
                      (service['total'] ?? 0).toStringAsFixed(2),
                      ttfRegular,
                      ttfMedium,
                    );
                  }).toList(),
                ),
              pw.SizedBox(height: 20),

              // Equipment Section
              if (equipments.isNotEmpty)
                _buildSection(
                  'Equipment Used',
                  equipments.map<pw.Widget>((equipment) {
                    return _buildDetailRow(
                      '•',
                      equipment['label'] ?? '',
                      ttfRegular,
                      ttfMedium,
                    );
                  }).toList(),
                ),
              pw.SizedBox(height: 20),

              // Payment Summary Section
              _buildSection('Payment Summary', [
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
                pw.Divider(color: PdfColor.fromHex('E0E0E0')),
                _buildPaymentRow(
                  'Total',
                  (totals['total'] ?? 0).toStringAsFixed(2),
                  ttfBold,
                  isTotal: true,
                ),
              ]),

              // Footer
              pw.Expanded(child: pw.SizedBox()),
              pw.Center(
                child: pw.Text(
                  'Thank you for choosing LeafEm',
                  style: pw.TextStyle(
                    font: ttfMedium,
                    fontSize: 14,
                    color: PdfColor.fromHex('2E7D32'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    // Save the PDF
    final output = await getTemporaryDirectory();
    final file = File(
      '${output.path}/appointment_${appointmentData['id']}.pdf',
    );
    await file.writeAsBytes(await pdf.save());

    // Open the PDF
    await OpenFile.open(file.path);
  }

  static pw.Widget _buildSection(String title, List<pw.Widget> children) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 8),
          decoration: pw.BoxDecoration(
            border: pw.Border(
              bottom: pw.BorderSide(
                color: PdfColor.fromHex('E0E0E0'),
                width: 1,
              ),
            ),
          ),
          child: pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 16,
              color: PdfColor.fromHex('2E7D32'),
            ),
          ),
        ),
        pw.SizedBox(height: 10),
        ...children,
      ],
    );
  }

  static pw.Widget _buildDetailRow(
    String label,
    String value,
    pw.Font regular,
    pw.Font medium, {
    PdfColor? statusColor,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 100,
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
                color: statusColor ?? PdfColor.fromHex('000000'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildServiceRow(
    String service,
    String quantity,
    String amount,
    pw.Font regular,
    pw.Font medium,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        children: [
          pw.Expanded(
            flex: 2,
            child: pw.Text(service, style: pw.TextStyle(font: medium)),
          ),
          pw.SizedBox(width: 50),
          pw.Text(
            'x$quantity',
            style: pw.TextStyle(
              font: regular,
              color: PdfColor.fromHex('757575'),
            ),
          ),
          pw.SizedBox(width: 50),
          pw.Text('\$$amount', style: pw.TextStyle(font: medium)),
        ],
      ),
    );
  }

  static pw.Widget _buildPaymentRow(
    String label,
    String amount,
    pw.Font font, {
    bool isTotal = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              font: font,
              fontSize: isTotal ? 16 : 14,
              color:
                  isTotal
                      ? PdfColor.fromHex('2E7D32')
                      : PdfColor.fromHex('000000'),
            ),
          ),
          pw.Text(
            '\$$amount',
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
}
