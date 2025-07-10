import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/bloc/user_type_bloc.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-overview.dart';
import 'package:leaf_em/screens/chats/chatscreen.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/utils/string_utils.dart';
import 'package:leaf_em/parent-pages/appointment-screens/select-payment-method.dart';
import 'package:provider/provider.dart';

class PaymentOverviewScreen extends StatefulWidget {
  final String appointmentId;
  const PaymentOverviewScreen({super.key, required this.appointmentId});

  @override
  State<PaymentOverviewScreen> createState() => _PaymentOverviewScreenState();
}

class _PaymentOverviewScreenState extends State<PaymentOverviewScreen> {
  Map<String, dynamic>? _appointmentData;
  bool _isLoading = true;
  String? _error;
  User? _user;

  @override
  void initState() {
    super.initState();
    _fetchAppointment();
    _fetchUser();
  }

  Future<void> _fetchUser() async {
    final state = context.read<UserBloc>().state;
    if (state is UserLoaded) {
      _user = state.user;
    }
  }

  Future<void> _fetchAppointment() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await AppointmentService().fetchAppointmentById(
        widget.appointmentId,
        userType: 'parent',
      );
      if (result['success'] == true) {
        setState(() {
          _appointmentData = result['data'];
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
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;

    final Map<String, dynamic>? totals = _appointmentData?['totals'];
    final double totalAmount = totals?['total']?.toDouble() ?? 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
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
          'Payment Overview',
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Unbounded-Medium',
            color: AppColors.darkGreen,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.black12,
      ),
      body: SafeArea(
        child:
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red[300],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error loading payment details',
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
                )
                : SingleChildScrollView(
                  padding: EdgeInsets.all(screenWidth * 0.04),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Payment Summary Section
                      _buildPaymentSummarySection(screenWidth, screenHeight),

                      SizedBox(height: screenHeight * 0.024),

                      // Equipment Section
                      _buildEquipmentSection(screenWidth, screenHeight),
                    ],
                  ),
                ),
      ),
      bottomNavigationBar:
          _isLoading || _error != null
              ? null
              : Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.04,
                  vertical: screenHeight * 0.02,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'MAKE PAYMENT',
                          onPressed:
                              _appointmentData == null
                                  ? null
                                  : () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) {
                                          return SelectPaymentMethod(
                                            appointmentId: widget.appointmentId,
                                            totalAmount: totalAmount,
                                          );
                                        },
                                      ),
                                    );
                                  },
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.03),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.mediumGreen,
                            width: 1.5,
                          ),
                        ),
                        child: IconButton(
                          onPressed: () {
                            final bool isPlantSitter =
                                context
                                    .read<UserTypeBloc>()
                                    .state
                                    .isPlantSitter;
                            final String receiverFirstName =
                                _appointmentData != null
                                    ? isPlantSitter
                                        ? _appointmentData!['plantParent']['firstName']
                                        : _appointmentData!['plantSitter']['firstName']
                                    : '';
                            final String receiverLastName =
                                _appointmentData != null
                                    ? isPlantSitter
                                        ? _appointmentData!['plantParent']['lastName']
                                        : _appointmentData!['plantSitter']['lastName']
                                    : '';
                            final String receiverId =
                                _appointmentData != null
                                    ? isPlantSitter
                                        ? _appointmentData!['plantParent']['id']
                                        : _appointmentData!['plantSitter']['id']
                                    : '';
                            final String appointmentId =
                                _appointmentData?['id'];
                            final String appointmentSlotId =
                                _appointmentData?['appointmentSlot']["id"];
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) {
                                  return ChatScreen(
                                    receiverFirstName: receiverFirstName,
                                    receiverLastName: receiverLastName,
                                    receiverId: receiverId,
                                    appointmentId: appointmentId,
                                    appointmentSlotId: appointmentSlotId,
                                  );
                                },
                              ),
                            );
                          },
                          icon: SvgPicture.asset(
                            'assets/icons/chat.svg',
                            color: AppColors.mediumGreen,
                            width: 24,
                            height: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildPaymentSummarySection(double screenWidth, double screenHeight) {
    if (_appointmentData == null) {
      return const SizedBox.shrink();
    }

    final List<dynamic> services = _appointmentData?['services'] ?? [];
    final Map<String, dynamic>? fees = _appointmentData?['fees'];
    final Map<String, dynamic>? totals = _appointmentData?['totals'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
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
              'Payment Summary',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Unbounded-Medium',
                color: AppColors.darkGreen,
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Payment Card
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
            children: [
              // Services
              ...services.map(
                (service) => _buildPaymentItem(
                  StringUtils.capitalizeWords(service['label'] ?? ''),
                  (service['total']?.toDouble() ?? 0.0).toStringAsFixed(2),
                ),
              ),

              if (services.isNotEmpty) ...[
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 16),
                  height: 1,
                  color: Colors.grey[200],
                ),
              ],

              // Subtotal
              if (totals?['subTotal'] != null)
                _buildPaymentItem(
                  'Subtotal',
                  (totals!['subTotal']?.toDouble() ?? 0.0).toStringAsFixed(2),
                  isBold: true,
                ),

              // Platform Fee
              if (fees?['platformFee'] != null) ...[
                const SizedBox(height: 8),
                _buildPaymentItem(
                  'Platform Fee',
                  (fees!['platformFee']?.toDouble() ?? 0.0).toStringAsFixed(2),
                ),
              ],

              // Stripe Fee
              if (fees?['stripeFee'] != null) ...[
                const SizedBox(height: 8),
                _buildPaymentItem(
                  'Processing Fee',
                  (fees!['stripeFee']?.toDouble() ?? 0.0).toStringAsFixed(2),
                ),
              ],

              // Tax
              if (fees?['tax'] != null &&
                  (fees!['tax']?.toDouble() ?? 0.0) > 0) ...[
                const SizedBox(height: 8),
                _buildPaymentItem(
                  'Tax',
                  (fees!['tax']?.toDouble() ?? 0.0).toStringAsFixed(2),
                ),
              ],

              // Total
              if (totals?['total'] != null) ...[
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 16),
                  height: 1.5,
                  color: Colors.grey[300],
                ),
                _buildPaymentItem(
                  'Total Amount',
                  (totals!['total']?.toDouble() ?? 0.0).toStringAsFixed(2),
                  isBold: true,
                  isTotal: true,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEquipmentSection(double screenWidth, double screenHeight) {
    final List<dynamic> equipments = _appointmentData?['equipments'] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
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
              'Parent Owned Equipment',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Unbounded-Medium',
                color: AppColors.darkGreen,
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Equipment Card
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
                        'The plant sitter will bring the following equipment:',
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
          'Sitter Will Bring All Equipment',
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'Outfit-SemiBold',
            color: AppColors.darkGreen,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Since you don\'t have equipment available, your plant sitter will bring all the necessary tools and supplies for this service.',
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
              Icons.eco_outlined,
              size: 16,
              color: AppColors.mediumGreen,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              StringUtils.capitalizeWords(equipmentName),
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
}
