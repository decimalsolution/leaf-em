import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/string_utils.dart';
import 'package:flutter/services.dart';

class EditServiceDialog extends StatefulWidget {
  final Map<String, dynamic> service;
  final Map<String, dynamic>? appointmentData;
  final Function(double) onRateUpdate;

  const EditServiceDialog({
    super.key,
    required this.service,
    required this.appointmentData,
    required this.onRateUpdate,
  });

  @override
  State<EditServiceDialog> createState() => _EditServiceDialogState();
}

class _EditServiceDialogState extends State<EditServiceDialog> {
  late TextEditingController _controller;
  String? errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _controller.text = ((widget.service['value'] as num?)?.toDouble() ?? 0.0)
        .toStringAsFixed(2);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final availableHeight = screenHeight - keyboardHeight - 40;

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
            children: [_buildHeader(), _buildContent()],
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
          colors: [
            AppColors.mediumGreen,
            AppColors.mediumGreen.withOpacity(0.8),
          ],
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
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.edit_rounded, color: Colors.white, size: 28),
          ),
          SizedBox(height: 16),
          Text(
            'Edit Service Rate',
            style: TextStyle(
              fontFamily: 'Unbounded-Bold',
              fontSize: 20,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 6),
          Text(
            StringUtils.capitalizeWords(
              widget.service['label'] ?? widget.service['type'],
            ),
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

  Widget _buildContent() {
    return Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOriginalRateInfo(),
          SizedBox(height: 20),
          _buildNewRateInput(),
          _buildQuantityPreview(),
          SizedBox(height: errorText == null ? 32 : 24),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildOriginalRateInfo() {
    final originalServices = widget.appointmentData?['services'] as List? ?? [];
    final serviceId = widget.service['_id'] ?? widget.service['id'];
    final originalService = originalServices.firstWhere(
      (s) => s['id'] == serviceId,
      orElse: () => null,
    );
    final originalRate =
        originalService != null
            ? (originalService['value'] as num?)?.toDouble() ?? 0.0
            : (widget.service['value'] as num?)?.toDouble() ?? 0.0;
    final quantity = (widget.service['quantity'] as num?)?.toInt() ?? 1;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppColors.mediumGreen,
            size: 20,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Original booking rate: \$${originalRate.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontFamily: 'Outfit-Medium',
                    fontSize: 14,
                    color: AppColors.mediumGreen,
                  ),
                ),
                if (quantity > 1) ...[
                  SizedBox(height: 4),
                  Text(
                    'Quantity: $quantity × \$${originalRate.toStringAsFixed(2)} = \$${(originalRate * quantity).toStringAsFixed(2)}',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 12,
                      color: AppColors.mediumGreen.withOpacity(0.8),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewRateInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'New Rate',
          style: TextStyle(
            fontFamily: 'Outfit-SemiBold',
            fontSize: 16,
            color: AppColors.darkGreen,
          ),
        ),
        SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.help_outline, size: 16, color: AppColors.sage),
            SizedBox(width: 6),
            Expanded(
              child: Text(
                'Enter the price per unit. Total is calculated automatically.',
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Outfit',
                  color: AppColors.sage,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(
              fontSize: 18,
              fontFamily: 'Outfit-Medium',
              color: AppColors.darkGreen,
              fontWeight: FontWeight.w600,
            ),
            inputFormatters: [
              DecimalTextInputFormatter(decimalRange: 2),
              LengthLimitingTextInputFormatter(7),
            ],
            decoration: InputDecoration(
              hintText: '0.00',
              hintStyle: TextStyle(
                color: Colors.grey[400],
                fontFamily: 'Outfit',
                fontSize: 18,
              ),
              prefixIcon: Container(
                margin: EdgeInsets.all(12),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.mediumGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.attach_money_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              suffixText: 'USD',
              suffixStyle: TextStyle(
                color: AppColors.mediumGreen,
                fontFamily: 'Outfit-Medium',
                fontSize: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.grey[200]!, width: 1.5),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.grey[200]!, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.mediumGreen, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.red, width: 1.5),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.red, width: 2),
              ),
              filled: true,
              fillColor: Colors.white,
              errorText: errorText,
              contentPadding: EdgeInsets.symmetric(
                vertical: 20,
                horizontal: 20,
              ),
            ),
            onChanged: (value) {
              setState(() {
                errorText = null;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuantityPreview() {
    final quantity = (widget.service['quantity'] as num?)?.toInt() ?? 1;

    if (quantity <= 1) return SizedBox.shrink();

    return Column(
      children: [
        SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.mediumGreen.withOpacity(0.05),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.mediumGreen.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Builder(
            builder: (context) {
              final newRate = double.tryParse(_controller.text) ?? 0.0;
              final newTotal = newRate * quantity;

              return Row(
                children: [
                  Icon(
                    Icons.calculate_outlined,
                    color: AppColors.mediumGreen,
                    size: 16,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'New total: $quantity × \$${newRate.toStringAsFixed(2)} = \$${newTotal.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Outfit-Medium',
                        color: AppColors.mediumGreen,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 16),
              side: BorderSide(color: Colors.grey[300]!, width: 1.5),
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
        SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: _handleUpdateRate,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mediumGreen,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 16),
              elevation: 2,
              shadowColor: AppColors.mediumGreen.withOpacity(0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_rounded, size: 20),
                SizedBox(width: 8),
                Text(
                  'Update Rate',
                  style: TextStyle(fontFamily: 'Outfit-Bold', fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _handleUpdateRate() {
    double? newRate = double.tryParse(_controller.text);
    if (newRate != null && newRate > 0) {
      widget.onRateUpdate(newRate);
      Navigator.of(context).pop();
    } else {
      setState(() {
        errorText = 'Please enter a valid rate greater than 0';
      });
    }
  }
}

// Add DecimalTextInputFormatter if not globally available
class DecimalTextInputFormatter extends TextInputFormatter {
  DecimalTextInputFormatter({this.decimalRange = 2});

  final int decimalRange;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text;

    // Allow empty string
    if (newText.isEmpty) {
      return newValue;
    }

    // Check if it's a valid number format
    if (!RegExp(r'^\d*\.?\d*$').hasMatch(newText)) {
      return oldValue;
    }

    // Check decimal places
    if (newText.contains('.')) {
      List<String> parts = newText.split('.');
      if (parts.length > 2) {
        return oldValue;
      }
      if (parts.length == 2 && parts[1].length > decimalRange) {
        return oldValue;
      }
    }

    return newValue;
  }
}
