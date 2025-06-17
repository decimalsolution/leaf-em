import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-overview.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/utils/string_utils.dart';
import 'package:leaf_em/parent-pages/appointment-screens/select-payment-method.dart';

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
        userType: 'parent',
      );
      if (result['success'] == true) {
        print("result: ${result['data']}");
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

    final List<dynamic> summaries =
        _appointmentData?['appointment_slot_service_summaries'] ?? [];
    final total = summaries.firstWhere(
      (s) => s['type'] == 'total',
      orElse: () => null,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        titleSpacing: -screenWidth * 0.02,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.green),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Payment Overview',
          style: TextStyle(
            color: AppColors.lightGreen,
            fontSize: 20,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
          child:
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? Center(child: Text(_error!))
                  : Column(
                    mainAxisSize: MainAxisSize.max,
                    verticalDirection: VerticalDirection.down,
                    children: [
                      _buildSummaryCard(context),
                      SizedBox(height: screenHeight * 0.02),
                      _buildChemicalEquipmentCard(context),
                    ],
                  ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04,
          vertical: screenHeight * 0.04,
        ),
        child: Row(
          children: [
            Expanded(
              child: CustomButton(
                text: 'PROCEED TO PAY',
                onPressed:
                    _appointmentData == null
                        ? null
                        : () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) {
                                return SelectPaymentMethod(
                                  appointmentId: widget.appointmentId,
                                  totalAmount: double.parse(
                                    total['value'].toString(),
                                  ),
                                );
                              },
                            ),
                          );
                        },
              ),
            ),
            SizedBox(width: screenWidth * 0.02),
            Container(
              decoration: BoxDecoration(
                color: Colors.transparent,
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.circular(screenWidth * 0.02),
                border: Border.all(
                  color: AppColors.darkGreen,
                  width: screenWidth * 0.002,
                ),
              ),
              child: IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) {
                        return const MainScreen(initialIndex: 3, userType: '');
                      },
                    ),
                  );
                },
                icon: SvgPicture.asset(
                  'assets/icons/chat.svg',
                  color: AppColors.darkGreen,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    if (_appointmentData == null) {
      return const SizedBox.shrink();
    }
    final List<dynamic> summaries =
        _appointmentData?['appointment_slot_service_summaries'] ?? [];
    final List<dynamic> serviceItems =
        summaries.where((s) => s['type'] == 'services').toList();
    final subTotal = summaries.firstWhere(
      (s) => s['type'] == 'sub_total',
      orElse: () => null,
    );
    final platformFee = summaries.firstWhere(
      (s) => s['type'] == 'platform_fee',
      orElse: () => null,
    );
    final total = summaries.firstWhere(
      (s) => s['type'] == 'total',
      orElse: () => null,
    );
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.03),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          ...serviceItems.map(
            (service) => _buildRowItem(
              StringUtils.capitalizeWords(service['label'] ?? ''),
              "\$${(service['value'] * service['quantity']).toStringAsFixed(2)}",
            ),
          ),
          Divider(height: screenHeight * 0.03, thickness: screenWidth * 0.002),
          if (subTotal != null)
            _buildRowItem(
              'Sub Total',
              "\$${double.parse(subTotal['value'].toString()).toStringAsFixed(2)}",
              bold: true,
            ),
          if (platformFee != null)
            _buildRowItem(
              'Platform Fees',
              "\$${double.parse(platformFee['value'].toString()).toStringAsFixed(2)}",
              bold: true,
            ),
          Divider(height: screenHeight * 0.02, thickness: screenWidth * 0.002),
          if (total != null)
            _buildRowItem(
              'Total',
              "\$${double.parse(total['value'].toString()).toStringAsFixed(2)}",
              bold: true,
              larger: true,
            ),
        ],
      ),
    );
  }

  Widget _buildChemicalEquipmentCard(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final List<dynamic> chemicalEquipment =
        _appointmentData?['equipments'] ?? [];
    print("chemicalEquipment: $chemicalEquipment");
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.03),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chemical/Equipment',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              fontFamily: 'Outfit-Bold',
            ),
          ),
          SizedBox(height: 8),
          ...chemicalEquipment.map(
            (equipment) => Column(
              children: [
                Text(
                  StringUtils.capitalizeWords(equipment['label'] ?? ''),
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                    fontFamily: 'Outfit-Medium',
                  ),
                ),
                SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRowItem(
    String title,
    String amount, {
    bool bold = false,
    bool larger = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontSize: larger ? 18 : 14,
              fontFamily: bold ? 'Outfit-Bold' : 'Outfit-Medium',
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontSize: larger ? 18 : 14,
              fontFamily: bold ? 'Outfit-Bold' : 'Outfit-Medium',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubItem(String title, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 13, color: Colors.black54),
        ),
        Text(
          amount,
          style: const TextStyle(fontSize: 13, color: Colors.black54),
        ),
      ],
    );
  }
}
