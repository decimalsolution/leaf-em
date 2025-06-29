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
import 'package:leaf_em/widgets/dispute_state_widgets.dart';

class DisputeStatus extends StatefulWidget {
  final String userType;
  DisputeStatus({super.key, required this.userType});

  @override
  _DisputeStatusState createState() => _DisputeStatusState();
}

class _DisputeStatusState extends State<DisputeStatus>
    with SingleTickerProviderStateMixin {
  final DisputeService _disputeService = DisputeService();
  List<Map<String, dynamic>> disputes = [];
  List<Map<String, dynamic>> disputesFiledByMe = [];
  List<Map<String, dynamic>> disputesAgainstMe = [];
  bool isLoading = true;
  String? errorMessage;
  User? currentUser;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    final state = context.read<UserBloc>().state;
    if (state is UserLoaded) {
      currentUser = state.user;
    }
    _fetchDisputes();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
          final allDisputes = List<Map<String, dynamic>>.from(disputesList);

          // Filter disputes based on current user
          _filterDisputes(allDisputes);

          setState(() {
            disputes = allDisputes;
            isLoading = false;
          });
        } else {
          setState(() {
            disputes = [];
            disputesFiledByMe = [];
            disputesAgainstMe = [];
            isLoading = false;
            errorMessage =
                'Invalid data format received - expected disputes array';
          });
        }
      } else {
        setState(() {
          disputes = [];
          disputesFiledByMe = [];
          disputesAgainstMe = [];
          isLoading = false;
          errorMessage = result['message'] ?? 'Failed to fetch disputes';
        });
      }
    } catch (e) {
      print('Error: $e');

      setState(() {
        disputes = [];
        disputesFiledByMe = [];
        disputesAgainstMe = [];
        isLoading = false;
        errorMessage = 'An error occurred: $e';
      });
    }
  }

  void _filterDisputes(List<Map<String, dynamic>> allDisputes) {
    if (currentUser == null) return;

    disputesFiledByMe = [];
    disputesAgainstMe = [];

    for (var dispute in allDisputes) {
      // Check if current user filed this dispute
      final raisedById =
          dispute['raisedBy']?['id']?.toString() ??
          dispute['raisedBy']?['_id']?.toString();

      // Check if dispute is against current user
      final againstId =
          dispute['against']?['id']?.toString() ??
          dispute['against']?['_id']?.toString();

      if (raisedById == currentUser!.id) {
        disputesFiledByMe.add(dispute);
      } else if (againstId == currentUser!.id) {
        disputesAgainstMe.add(dispute);
      }
    }
  }

  void _showDisputeDetails(
    BuildContext context,
    Map<String, dynamic> dispute, {
    bool autoRespond = false,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => DisputeDetails(
              disputeId: dispute['id'],
              userType: widget.userType,
              userId: currentUser?.id ?? '',
              autoRespond: autoRespond,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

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
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(48),
          child: Container(
            color: AppColors.darkGreen,
            child: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              labelStyle: TextStyle(
                fontFamily: 'Outfit-Bold',
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              unselectedLabelStyle: TextStyle(
                fontFamily: 'Outfit-Medium',
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
              tabs: [
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person_outline, size: 18),
                      SizedBox(width: 6),
                      Text('Filed by Me'),
                      if (disputesFiledByMe.isNotEmpty) ...[
                        SizedBox(width: 6),
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              '${disputesFiledByMe.length}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.gavel_outlined, size: 18),
                      SizedBox(width: 6),
                      Text('Against Me'),
                      if (disputesAgainstMe.isNotEmpty) ...[
                        SizedBox(width: 6),
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              '${disputesAgainstMe.length}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _buildBody(screenWidth, screenHeight),
    );
  }

  Widget _buildBody(double screenWidth, double screenHeight) {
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

    return TabBarView(
      controller: _tabController,
      children: [
        _buildDisputesList(
          screenWidth,
          screenHeight,
          disputesFiledByMe,
          'Filed by Me',
          'You haven\'t filed any disputes yet.',
          Icons.person_outline,
        ),
        _buildDisputesList(
          screenWidth,
          screenHeight,
          disputesAgainstMe,
          'Against Me',
          'No disputes have been filed against you.',
          Icons.gavel_outlined,
        ),
      ],
    );
  }

  Widget _buildDisputesList(
    double screenWidth,
    double screenHeight,
    List<Map<String, dynamic>> disputesList,
    String title,
    String emptyMessage,
    IconData emptyIcon,
  ) {
    if (disputesList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.lightGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Icon(emptyIcon, size: 40, color: AppColors.mediumGreen),
            ),
            SizedBox(height: 20),
            Text(
              emptyMessage,
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-Medium',
                color: AppColors.mediumGreen,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
              child: Text(
                title,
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
              itemCount: disputesList.length,
              itemBuilder: (context, index) {
                var dispute = disputesList[index];
                final againstId =
                    dispute['against']?['id']?.toString() ??
                    dispute['against']?['_id']?.toString();
                final isAgainstMe = currentUser?.id == againstId;

                return DisputeCard(
                  dispute: dispute,
                  screenWidth: screenWidth,
                  screenHeight: screenHeight,
                  onViewDetails: () => _showDisputeDetails(context, dispute),
                  onRespond:
                      isAgainstMe
                          ? () => _showDisputeDetails(
                            context,
                            dispute,
                            autoRespond: true,
                          )
                          : null,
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
