import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/appointment_header.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/services/users_service.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/widgets/appointment/summary_cards.dart';
import 'package:leaf_em/widgets/appointment/services_summary_card.dart';
import 'package:leaf_em/widgets/appointment/schedule_summary_card.dart';
import 'package:leaf_em/widgets/dialogs/summary_success_dialog.dart';
import 'package:leaf_em/utils/summary_helpers.dart';

class Summary extends StatefulWidget {
  const Summary({super.key});

  @override
  State<Summary> createState() => _SummaryState();
}

class _SummaryState extends State<Summary> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _isLoading = false;

  // Sitter details state
  User? _selectedSitter;
  bool _isLoadingSitter = false;
  String? _sitterError;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();
    _fetchSitterDetails();
  }

  Future<void> _fetchSitterDetails() async {
    final state = ServiceSelectionState();
    if (state.sitterId.isEmpty) return;

    setState(() {
      _isLoadingSitter = true;
      _sitterError = null;
    });

    try {
      final result = await UsersService().fetchSitterById(state.sitterId);
      if (result['success'] == true && result['data'] != null) {
        setState(() {
          _selectedSitter = User.fromJson(result['data']);
          _isLoadingSitter = false;
        });
      } else {
        setState(() {
          _sitterError = result['message'] ?? 'Failed to fetch sitter details';
          _isLoadingSitter = false;
        });
      }
    } catch (e) {
      setState(() {
        _sitterError = e.toString();
        _isLoadingSitter = false;
      });
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final state = ServiceSelectionState();

    // Update combined services to ensure latest data
    state.updateCombinedPottedServices();
    state.updateCombinedBedGardenServices();

    // Calculate pricing
    final pricing = SummaryHelpers.calculatePricing(state);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header Section
            Container(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: size.width * 0.04),
                child: AppointmentHeader(
                  title: 'SUMMARY',
                  currentStep: 6,
                  totalSteps: 6,
                  screenHeight: size.height,
                  icon: Icons.receipt_long_rounded,
                  onBackPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ),

            // Content Section
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(size.width * 0.03),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Instructions Card
                        SummaryCards.buildInstructionsCard(size),
                        SizedBox(height: size.height * 0.02),

                        // Sitter Details Card
                        SummaryCards.buildSitterDetailsCard(
                          size,
                          selectedSitter: _selectedSitter,
                          isLoadingSitter: _isLoadingSitter,
                          sitterError: _sitterError,
                        ),
                        SizedBox(height: size.height * 0.02),

                        // Selected Plants Card (only show if plants are selected)
                        if (SummaryHelpers.shouldShowPlantsSection(state)) ...[
                          SummaryCards.buildSelectedPlantsCard(size, state),
                          SizedBox(height: size.height * 0.02),
                        ],

                        // Equipment Summary Card (only show if equipment is selected)
                        if (SummaryHelpers.shouldShowEquipmentSection(
                          state,
                        )) ...[
                          SummaryCards.buildEquipmentSummaryCard(size, state),
                          SizedBox(height: size.height * 0.02),
                        ],

                        // Schedule Summary Card
                        ScheduleSummaryCard.build(size, state),
                        SizedBox(height: size.height * 0.02),

                        // Plant Care Services Card (2nd last)
                        if (SummaryHelpers.shouldShowServicesSection(
                          state,
                        )) ...[
                          ServicesSummaryCard.build(size, state),
                          SizedBox(height: size.height * 0.02),
                        ],

                        // Pricing Summary Card (last)
                        SummaryCards.buildPricingSummaryCard(
                          size,
                          pricing['subtotal']!,
                          pricing['platformFee']!,
                          pricing['total']!,
                        ),
                        SizedBox(height: size.height * 0.02),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Bottom Section with Send Request Button
            Container(
              color: Colors.white,
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(size.width * 0.03),
                  child: CustomButton(
                    text:
                        _isLoading ? 'SENDING REQUEST...' : 'SEND YOUR REQUEST',
                    onPressed:
                        _isLoading ? null : () => _sendRequest(context, state),
                    backgroundColor: AppColors.coral,
                    textColor: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendRequest(
    BuildContext context,
    ServiceSelectionState state,
  ) async {
    setState(() {
      _isLoading = true;
    });

    final appointmentData = SummaryHelpers.buildAppointmentData(state);
    final result = await AppointmentService().createAppointment(
      appointmentData,
    );

    setState(() {
      _isLoading = false;
    });

    if (result['success'] == true) {
      SummarySuccessDialog.show(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to send request'),
          backgroundColor: AppColors.coral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }
}
