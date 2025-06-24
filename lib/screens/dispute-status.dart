import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/models/user.dart';
import 'package:leaf_em/screens/dispute-details.dart';
import 'package:leaf_em/services/dispute_service.dart';
import 'package:leaf_em/utils/dispute_utils.dart';
import 'package:leaf_em/widgets/dispute_card.dart';
import 'package:leaf_em/widgets/dispute_dialogs.dart';
import 'package:leaf_em/widgets/dispute_state_widgets.dart';

class DisputeStatus extends StatefulWidget {
  final String userType;
  DisputeStatus({super.key, required this.userType});

  @override
  _DisputeStatusState createState() => _DisputeStatusState();
}

class _DisputeStatusState extends State<DisputeStatus> {
  final DisputeService _disputeService = DisputeService();
  List<Map<String, dynamic>> disputes = [];
  bool isLoading = true;
  String? errorMessage;
  User? currentUser;

  @override
  void initState() {
    super.initState();
    final state = context.read<UserBloc>().state;
    if (state is UserLoaded) {
      currentUser = state.user;
    }
    _fetchDisputes();
  }

  Future<void> _fetchDisputes() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await _disputeService.fetchDisputes();

      if (result['success'] == true) {
        final data = result['data'];
        if (data is Map && data['disputes'] is List) {
          final disputesList = data['disputes'] as List;
          setState(() {
            disputes = List<Map<String, dynamic>>.from(disputesList);
            isLoading = false;
          });
        } else {
          setState(() {
            disputes = [];
            isLoading = false;
            errorMessage =
                'Invalid data format received - expected disputes array';
          });
        }
      } else {
        setState(() {
          disputes = [];
          isLoading = false;
          errorMessage = result['message'] ?? 'Failed to fetch disputes';
        });
      }
    } catch (e) {
      print('Error: $e');

      setState(() {
        disputes = [];
        isLoading = false;
        errorMessage = 'An error occurred: $e';
      });
    }
  }

  void _showDisputeDetails(BuildContext context, Map<String, dynamic> dispute) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => DisputeDetails(
              disputeId: dispute['id'],
              userType: widget.userType,
              userId: currentUser?.id ?? '',
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final bool isSitter = widget.userType.toLowerCase().contains('sitter');

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.darkGreen,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, size: 20, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Dispute Status',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontFamily: 'Unbounded-Bold',
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: _fetchDisputes,
          ),
        ],
      ),
      body: _buildBody(screenWidth, screenHeight, isSitter),
    );
  }

  Widget _buildBody(double screenWidth, double screenHeight, bool isSitter) {
    if (isLoading) {
      return DisputeLoadingState();
    }

    if (errorMessage != null) {
      return DisputeErrorState(
        errorMessage: errorMessage,
        onRetry: _fetchDisputes,
        screenWidth: screenWidth,
        screenHeight: screenHeight,
      );
    }

    if (disputes.isEmpty) {
      return DisputeEmptyState(
        isSitter: isSitter,
        screenWidth: screenWidth,
        screenHeight: screenHeight,
      );
    }

    return _buildDisputesList(screenWidth, screenHeight, disputes, isSitter);
  }

  Widget _buildDisputesList(
    double screenWidth,
    double screenHeight,
    List<Map<String, dynamic>> disputes,
    bool isSitter,
  ) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
              child: Text(
                isSitter ? 'Disputes Against You' : 'Your Dispute History',
                style: TextStyle(
                  fontSize: 24,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: disputes.length,
              itemBuilder: (context, index) {
                var dispute = disputes[index];

                return DisputeCard(
                  dispute: dispute,
                  screenWidth: screenWidth,
                  screenHeight: screenHeight,
                  onViewDetails: () => _showDisputeDetails(context, dispute),
                  onRespond: () => showDisputeResponseDialog(context, dispute),
                  userId: currentUser?.id ?? '',
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
