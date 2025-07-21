import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/bloc/user_type_bloc.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/screens/chats/chatscreen.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/utils/string_utils.dart';
import 'package:leaf_em/parent-pages/appointment-screens/select-payment-method.dart';
import 'package:leaf_em/widgets/appointment/payment_summary_widget.dart';
import 'package:leaf_em/widgets/equipment_section_widget.dart';
import 'package:leaf_em/utils/appointment_overview_helpers.dart';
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

  // Transform appointment data to summaries format for PaymentSummaryWidget
  List<Map<String, dynamic>> _getPaymentSummaries() {
    if (_appointmentData == null) return [];

    final services = _appointmentData!['services'] ?? [];
    final totals = _appointmentData!['totals'];
    final fees = _appointmentData!['fees'];

    return AppointmentOverviewHelpers.convertServicesToSummaries(
      services,
      totals,
      fees,
    );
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
                      // Payment Summary Section using reusable widget
                      PaymentSummaryWidget(
                        summaries: _getPaymentSummaries(),
                        appointmentData: _appointmentData,
                        userType: 'plant_parent',
                        isEditing: false,
                        saveChanges: false,
                        onServiceUpdate: (service, newPrice) {
                          // Not used in payment overview - read-only display
                        },
                      ),

                      SizedBox(height: screenHeight * 0.024),

                      // Equipment Section using reusable widget
                      EquipmentSectionWidget(
                        equipments: _appointmentData?['equipments'] ?? [],
                        customEquipments:
                            _appointmentData?['customChemicalEquipment'] ??
                            _appointmentData?['appointmentSlot']?['customChemicalEquipment'] ??
                            [],
                      ),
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
                                    Navigator.of(context).pushReplacement(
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
}
