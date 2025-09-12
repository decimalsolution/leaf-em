import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/services/pdf_service.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_file/open_file.dart';
import 'package:intl/intl.dart';

class AppointmentShareService {
  static Future<void> shareAppointmentDetails(
    BuildContext context,
    Map<String, dynamic>? appointmentData,
    List<dynamic>? checkoutImages,
    Function(bool) setLoadingState,
  ) async {
    try {
      if (appointmentData == null) return;

      setLoadingState(true);

      // Add checkout images and API base URL to the data
      final Map<String, dynamic> pdfData = {
        ...appointmentData,
        'checkoutImages': checkoutImages,
        'apiBaseUrl': apiBaseUrl,
      };

      // Generate the PDF file path
      final String? pdfPath = await PDFService.generateAppointmentPDF(pdfData);

      if (pdfPath != null && context.mounted) {
        // Share the PDF file
        try {
          final file = XFile(pdfPath);
          await Share.shareXFiles(
            [file],
            subject: "Leaf'Em - Appointment Summary",
            text:
                "Here is your appointment summary from Leaf'Em for Appointment ID: ${appointmentData["_id"] ?? appointmentData["id"]}",
          );
        } catch (shareError) {
          print('Error sharing file: $shareError');
          // Fallback to clipboard if sharing fails
          await _shareAsText(context, appointmentData);
        }
      }
    } catch (e) {
      print('Error in shareAppointmentDetails: $e');
      if (context.mounted) {
        _showErrorSnackBar(context, 'Error sharing appointment details');
      }
    } finally {
      setLoadingState(false);
    }
  }

  static Future<void> downloadAppointmentDetails(
    BuildContext context,
    Map<String, dynamic>? appointmentData,
    List<dynamic>? checkoutImages,
    Function(bool) setLoadingState,
  ) async {
    try {
      if (appointmentData == null) return;

      setLoadingState(true);

      // Add checkout images and API base URL to the data
      final Map<String, dynamic> pdfData = {
        ...appointmentData,
        'checkoutImages': checkoutImages,
        'apiBaseUrl': apiBaseUrl,
      };

      final String? pdfPath = await PDFService.generateAppointmentPDF(pdfData);

      if (pdfPath != null && context.mounted) {
        // Open the generated PDF file
        await OpenFile.open(pdfPath);

        _showSuccessSnackBar(
          context,
          'PDF generated successfully!',
          duration: const Duration(seconds: 4),
        );
      }
    } catch (e) {
      print('Error in downloadAppointmentDetails: $e');
      if (context.mounted) {
        _showErrorSnackBar(context, 'Error generating PDF');
      }
    } finally {
      setLoadingState(false);
    }
  }

  static Future<void> _shareAsText(
    BuildContext context,
    Map<String, dynamic> appointmentData,
  ) async {
    final plantSitter = appointmentData['plantSitter'] ?? {};
    final services = appointmentData['services'] ?? [];
    final totals = appointmentData['totals'] ?? {};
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
    if (context.mounted) {
      _showSuccessSnackBar(context, 'Appointment details copied to clipboard!');
    }
  }

  static void _showSuccessSnackBar(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 2),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.mediumGreen,
        behavior: SnackBarBehavior.floating,
        duration: duration,
      ),
    );
  }

  static void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
