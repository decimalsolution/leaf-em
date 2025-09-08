import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/services/transaction_service.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class Wallet extends StatefulWidget {
  final bool showBackChevron;
  const Wallet({super.key, this.showBackChevron = true});

  @override
  _WalletState createState() => _WalletState();
}

class _WalletState extends State<Wallet> with SingleTickerProviderStateMixin {
  final TransactionService _transactionService = TransactionService();
  final DateRangePickerController _datePickerController =
      DateRangePickerController();
  bool _isPickerVisible = false;
  late DateTimeRange _selectedDateRange;
  late String _dateRangeText;
  bool _hasSelectedRange = false;
  List<Map<String, dynamic>> paidTransactions = [];
  List<Map<String, dynamic>> unpaidTransactions = [];
  List<Map<String, dynamic>> paidDeductions = [];
  List<Map<String, dynamic>> unpaidDeductions = [];
  bool isLoading = true;
  String? errorMessage;
  double totalAmount = 0.0;
  double totalDeductions = 0.0;
  TabController? _tabController;
  bool _isSummaryCardExpanded = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _initializeDateRange();
    _fetchTransactions();
  }

  void _initializeDateRange() {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);

    _selectedDateRange = DateTimeRange(
      start: firstDayOfMonth,
      end: lastDayOfMonth,
    );

    final formatter = DateFormat('MMM d');
    final startText = formatter.format(firstDayOfMonth);
    final endText = formatter.format(lastDayOfMonth);
    final yearText = DateFormat(', yyyy').format(lastDayOfMonth);

    _dateRangeText = '$startText - $endText$yearText';
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> _fetchTransactions() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      // Fetch transactions
      final transactionResult = await _transactionService.fetchTransactions(
        startDate: _hasSelectedRange ? _selectedDateRange.start : null,
        endDate: _hasSelectedRange ? _selectedDateRange.end : null,
      );

      // Fetch sitter deductions
      final deductionResult = await _transactionService.fetchSitterDeductions(
        startDate: _hasSelectedRange ? _selectedDateRange.start : null,
        endDate: _hasSelectedRange ? _selectedDateRange.end : null,
      );
      print('Sitter deductions data: ${deductionResult['data']}');

      if (transactionResult['success']) {
        final data = transactionResult['data'];
        print(data);
        paidTransactions = List<Map<String, dynamic>>.from(
          data['paidTransactions'] ?? [],
        );
        unpaidTransactions = List<Map<String, dynamic>>.from(
          data['unpaidTransactions'] ?? [],
        );
        totalAmount = (data['total'] ?? 0).toDouble();

        // Map the transactions to include formatted date
        paidTransactions =
            paidTransactions.map((transaction) {
              final createdAt = DateTime.parse(transaction['created_at']);
              return {
                ...transaction,
                'date': DateFormat('MM-dd-yyyy').format(createdAt),
                'createdAt': createdAt,
              };
            }).toList();

        unpaidTransactions =
            unpaidTransactions.map((transaction) {
              final createdAt = DateTime.parse(transaction['created_at']);
              return {
                ...transaction,
                'date': DateFormat('MM-dd-yyyy').format(createdAt),
                'createdAt': createdAt,
              };
            }).toList();
      } else {
        errorMessage =
            transactionResult['message'] ?? 'Failed to fetch transactions';
      }

      // Handle sitter deductions data
      if (deductionResult['success']) {
        final deductionData = deductionResult['data'];
        print(deductionData);

        // Map according to actual API response structure
        paidDeductions = List<Map<String, dynamic>>.from(
          deductionData['processedDeductions'] ?? [],
        );
        unpaidDeductions = List<Map<String, dynamic>>.from(
          deductionData['pendingDeductions'] ?? [],
        );
        totalDeductions = (deductionData['total'] ?? 0).toDouble();

        // Map the deductions to include formatted date
        paidDeductions =
            paidDeductions.map((deduction) {
              final createdAt = DateTime.parse(deduction['created_at']);
              return {
                ...deduction,
                'date': DateFormat('MM-dd-yyyy').format(createdAt),
                'createdAt': createdAt,
                'status':
                    'processed', // Processed deductions are considered paid
              };
            }).toList();

        unpaidDeductions =
            unpaidDeductions.map((deduction) {
              final createdAt = DateTime.parse(deduction['created_at']);
              return {
                ...deduction,
                'date': DateFormat('MM-dd-yyyy').format(createdAt),
                'createdAt': createdAt,
                'status': 'pending', // Pending deductions are not yet deducted
              };
            }).toList();
      } else {
        // If deductions API fails, set empty lists (non-blocking)
        paidDeductions = [];
        unpaidDeductions = [];
        totalDeductions = 0.0;
        print('Sitter deductions fetch failed: ${deductionResult['message']}');
      }
    } catch (e) {
      errorMessage = 'An error occurred while fetching data';
      paidDeductions = [];
      unpaidDeductions = [];
      totalDeductions = 0.0;
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  double get totalPaidAmount {
    return paidTransactions.fold(
      0.0,
      (sum, transaction) =>
          sum + (transaction['sitter_percentage'] ?? 0).toDouble(),
    );
  }

  double get totalUnpaidAmount {
    return unpaidTransactions.fold(
      0.0,
      (sum, transaction) =>
          sum + (transaction['sitter_percentage'] ?? 0).toDouble(),
    );
  }

  double get totalPaidDeductions {
    return paidDeductions.fold(
      0.0,
      (sum, deduction) => sum + (deduction['amount'] ?? 0).toDouble(),
    );
  }

  double get totalUnpaidDeductions {
    return unpaidDeductions.fold(
      0.0,
      (sum, deduction) => sum + (deduction['amount'] ?? 0).toDouble(),
    );
  }

  double get netEarnings {
    // Only subtract processed (paid) deductions
    return totalAmount - totalPaidDeductions;
  }

  void _updateDateRangeText(PickerDateRange range) {
    if (range.startDate != null && range.endDate != null) {
      final formatter = DateFormat('MMM d');
      final startText = formatter.format(range.startDate!);
      final endText = formatter.format(range.endDate!);
      final yearText = DateFormat(', yyyy').format(range.endDate!);

      setState(() {
        _dateRangeText = '$startText - $endText$yearText';
        _selectedDateRange = DateTimeRange(
          start: range.startDate!,
          end: range.endDate!,
        );
        _hasSelectedRange = true;
      });
    }
  }

  void _fetchPaymentData() {
    setState(() {
      _isPickerVisible = false;
    });
    _fetchTransactions();
  }

  void _clearDateFilter() {
    if (!mounted) return;

    setState(() {
      _isPickerVisible = false;
      _hasSelectedRange = false;
      _dateRangeText = 'Select date range';
    });
    _fetchTransactions();
  }

  String _getTransactionDescription(Map<String, dynamic> transaction) {
    final type = transaction['type']?.toString().toLowerCase() ?? '';
    final status = transaction['status']?.toString().toLowerCase() ?? '';

    if (type == 'tip') {
      return 'Tip received for plant care service';
    } else if (status.contains('refund')) {
      return 'Refunded plant care service payment';
    } else if (status.contains('succeeded') || status.contains('paid')) {
      return 'Plant care service payment received';
    } else {
      return 'Plant care service payment';
    }
  }

  Color _getStatusColor(Map<String, dynamic> transaction, String arrayType) {
    final status = transaction['status']?.toString().toLowerCase() ?? '';

    // Use array type to determine payment status - trust backend categorization
    if (arrayType == 'paid') {
      return AppColors.darkGreen;
    } else if (arrayType == 'unpaid') {
      return Colors.orange;
    }

    // Fallback to status for other cases (refunds, errors, etc.)
    if (status.contains('refund')) {
      return Colors.orange;
    } else if (status.contains('succeeded') || status.contains('paid')) {
      return AppColors.darkGreen;
    } else if (status.contains('failed') || status.contains('error')) {
      return Colors.red;
    } else {
      return AppColors.mediumGreen;
    }
  }

  String _getStatusText(Map<String, dynamic> transaction, String arrayType) {
    final status = transaction['status']?.toString().toLowerCase() ?? '';

    // Use array type to determine payment status - trust backend categorization
    if (arrayType == 'paid') {
      return 'Paid';
    } else if (arrayType == 'unpaid') {
      return 'Pending';
    }

    // Fallback to status for other cases (refunds, errors, etc.)
    if (status.contains('refund')) {
      return 'Refunded';
    } else if (status.contains('succeeded') || status.contains('paid')) {
      return 'Paid';
    } else if (status.contains('failed')) {
      return 'Failed';
    } else if (status.contains('error')) {
      return 'Error';
    } else {
      return status.toUpperCase();
    }
  }

  String _getDeductionDescription(Map<String, dynamic> deduction) {
    final reason = deduction['reason']?.toString().toLowerCase() ?? '';
    final type = deduction['type']?.toString().toLowerCase() ?? '';

    if (reason.contains('reschedule') || type.contains('reschedule')) {
      return 'Deduction for rescheduling appointment';
    } else if (reason.contains('cancel') || type.contains('cancel')) {
      return 'Deduction for cancelling appointment';
    } else if (reason.contains('late') || type.contains('late')) {
      return 'Deduction for late cancellation/reschedule';
    } else if (reason.contains('penalty') || type.contains('penalty')) {
      return 'Penalty deduction for policy violation';
    } else {
      return 'Service deduction';
    }
  }

  Color _getDeductionStatusColor(Map<String, dynamic> deduction) {
    final status = deduction['status']?.toString().toLowerCase() ?? '';
    final isDeducted = deduction['is_deducted'] ?? false;

    if (status == 'processed' || isDeducted) {
      return Colors.red;
    } else if (status == 'pending' || !isDeducted) {
      return Colors.orange;
    } else {
      return Colors.orange;
    }
  }

  String _getDeductionStatusText(Map<String, dynamic> deduction) {
    final status = deduction['status']?.toString().toLowerCase() ?? '';
    final isDeducted = deduction['is_deducted'] ?? false;

    if (status == 'processed' || isDeducted) {
      return 'Deducted';
    } else if (status == 'pending' || !isDeducted) {
      return 'Pending';
    } else {
      return 'Pending';
    }
  }

  String _getAppointmentId(dynamic appointmentData) {
    if (appointmentData is Map) {
      return appointmentData['appointment_no'] != null
          ? '${appointmentData['appointment_no']}'
          : appointmentData['_id']?.toString() != null
          ? '${'${appointmentData['_id']?.toString()}'.substring(0, 8)}...'
          : '';
    }
    return appointmentData?.toString() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: widget.showBackChevron ? size.width * -0.03 : 0,
        elevation: 0,
        backgroundColor: AppColors.darkGreen,
        leading:
            widget.showBackChevron
                ? IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios,
                    size: size.width * 0.05,
                    color: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(context),
                )
                : null,
        title: Text(
          'Earnings',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(0),
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.lightGreen.withOpacity(0.6),
                  AppColors.mediumGreen.withOpacity(0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),
      body:
          isLoading
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.darkGreen,
                      ),
                    ),
                    SizedBox(height: size.height * 0.02),
                    Text(
                      'Loading transactions...',
                      style: TextStyle(
                        color: AppColors.gray,
                        fontSize: 14,
                        fontFamily: 'Outfit-Regular',
                      ),
                    ),
                  ],
                ),
              )
              : errorMessage != null
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: size.width * 0.15,
                      color: Colors.red.shade300,
                    ),
                    SizedBox(height: size.height * 0.02),
                    Text(
                      'Error Loading Transactions',
                      style: TextStyle(
                        fontSize: 18,
                        fontFamily: 'Unbounded-SemiBold',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    SizedBox(height: size.height * 0.01),
                    Text(
                      errorMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Outfit-Regular',
                        color: AppColors.gray,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: size.height * 0.03),
                    ElevatedButton(
                      onPressed: _fetchTransactions,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.darkGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            size.width * 0.025,
                          ),
                        ),
                      ),
                      child: Text(
                        'Retry',
                        style: TextStyle(fontFamily: 'Outfit-SemiBold'),
                      ),
                    ),
                  ],
                ),
              )
              : RefreshIndicator(
                onRefresh: _fetchTransactions,
                color: AppColors.darkGreen,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(size.width * 0.03),
                  physics: AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Summary Card
                      _buildSummaryCard(size),
                      SizedBox(height: size.height * 0.015),

                      // Date Filter Section
                      _buildDateFilterSection(size),
                      SizedBox(height: size.height * 0.015),

                      // Tab Section
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(
                            size.width * 0.025,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child:
                            _tabController != null
                                ? Column(
                                  children: [
                                    TabBar(
                                      controller: _tabController!,
                                      indicatorColor: AppColors.darkGreen,
                                      labelColor: AppColors.darkGreen,
                                      unselectedLabelColor: AppColors.gray,
                                      labelStyle: TextStyle(
                                        fontFamily: 'Outfit-SemiBold',
                                        fontSize: 16,
                                      ),
                                      unselectedLabelStyle: TextStyle(
                                        fontFamily: 'Outfit-Regular',
                                        fontSize: 16,
                                      ),
                                      tabs: const [
                                        Tab(text: 'Paid'),
                                        Tab(text: 'Unpaid'),
                                        Tab(text: 'Deductions'),
                                      ],
                                    ),
                                    Container(
                                      height: size.height * 0.4,
                                      padding: EdgeInsets.all(
                                        size.width * 0.03,
                                      ),
                                      child: TabBarView(
                                        controller: _tabController!,
                                        children: [
                                          _buildTransactionList(
                                            paidTransactions,
                                            size,
                                            'PAID',
                                          ),
                                          _buildTransactionList(
                                            unpaidTransactions,
                                            size,
                                            'UNPAID',
                                          ),
                                          _buildDeductionsList(size),
                                        ],
                                      ),
                                    ),
                                  ],
                                )
                                : Container(
                                  height: size.height * 0.4,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.darkGreen,
                                      ),
                                    ),
                                  ),
                                ),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildSummaryCard(Size size) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.darkGreen, AppColors.mediumGreen],
        ),
        borderRadius: BorderRadius.circular(size.width * 0.03),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.25),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with wallet icon and expand/collapse button
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(size.width * 0.02),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(size.width * 0.015),
                ),
                child: Icon(
                  Icons.account_balance_wallet,
                  color: Colors.white,
                  size: size.width * 0.05,
                ),
              ),
              Spacer(),
              // Expand/Collapse button
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isSummaryCardExpanded = !_isSummaryCardExpanded;
                  });
                },
                child: Container(
                  padding: EdgeInsets.all(size.width * 0.015),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(size.width * 0.02),
                  ),
                  child: AnimatedRotation(
                    turns: _isSummaryCardExpanded ? 0.5 : 0,
                    duration: Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.white,
                      size: size.width * 0.05,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: size.height * 0.015),

          // Main earnings display (always visible)
          Text(
            'Net Earnings',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
              fontFamily: 'Outfit-Regular',
            ),
          ),
          SizedBox(height: size.height * 0.003),
          Text(
            '\$${netEarnings.toStringAsFixed(2)}',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontFamily: 'Unbounded-Bold',
              fontWeight: FontWeight.w900,
            ),
          ),

          // Quick stats (always visible)
          SizedBox(height: size.height * 0.01),
          Row(
            children: [
              Expanded(
                child: _buildQuickStat(
                  'Paid',
                  '\$${totalPaidAmount.toStringAsFixed(2)}',
                  Icons.check_circle,
                  AppColors.lightGreen,
                  size,
                ),
              ),
              SizedBox(width: size.width * 0.02),
              Expanded(
                child: _buildQuickStat(
                  'Pending',
                  '\$${totalUnpaidAmount.toStringAsFixed(2)}',
                  Icons.pending,
                  Colors.orange.shade200,
                  size,
                ),
              ),
            ],
          ),

          // Expandable detailed information
          AnimatedContainer(
            duration: Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            height: _isSummaryCardExpanded ? null : 0,
            child:
                _isSummaryCardExpanded
                    ? Column(
                      children: [
                        SizedBox(height: size.height * 0.015),

                        // Detailed breakdown
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Colors.white.withOpacity(0.7),
                              size: size.width * 0.03,
                            ),
                            SizedBox(width: size.width * 0.015),
                            Flexible(
                              child: Text(
                                'Gross: \$${totalAmount.toStringAsFixed(2)} - Processed Deductions: \$${totalPaidDeductions.toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 11,
                                  fontFamily: 'Outfit-Regular',
                                ),
                              ),
                            ),
                          ],
                        ),

                        if (totalUnpaidDeductions > 0)
                          Padding(
                            padding: EdgeInsets.only(top: size.height * 0.003),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  color: Colors.orange.shade200,
                                  size: size.width * 0.03,
                                ),
                                SizedBox(width: size.width * 0.015),
                                Flexible(
                                  child: Text(
                                    'Pending Deductions: \$${totalUnpaidDeductions.toStringAsFixed(2)} (will be deducted in the future)',
                                    style: TextStyle(
                                      color: Colors.orange.shade100,
                                      fontSize: 11,
                                      fontFamily: 'Outfit-Regular',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        SizedBox(height: size.height * 0.015),

                        // Detailed breakdown section
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.check_circle,
                                        color: AppColors.lightGreen,
                                        size: size.width * 0.035,
                                      ),
                                      SizedBox(width: size.width * 0.015),
                                      Text(
                                        'Paid: \$${totalPaidAmount.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.9),
                                          fontSize: 12,
                                          fontFamily: 'Outfit-Regular',
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: size.height * 0.005),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.pending,
                                        color: AppColors.lightGreen,
                                        size: size.width * 0.035,
                                      ),
                                      SizedBox(width: size.width * 0.015),
                                      Text(
                                        'Unpaid: \$${totalUnpaidAmount.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.9),
                                          fontSize: 12,
                                          fontFamily: 'Outfit-Regular',
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: size.height * 0.005),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.remove_circle_outline,
                                        color: Colors.red.shade200,
                                        size: size.width * 0.035,
                                      ),
                                      SizedBox(width: size.width * 0.015),
                                      Text(
                                        'Deductions: \$${totalDeductions.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.9),
                                          fontSize: 12,
                                          fontFamily: 'Outfit-Regular',
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${paidTransactions.length + unpaidTransactions.length} transactions',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 12,
                                    fontFamily: 'Outfit-Regular',
                                  ),
                                ),
                                SizedBox(height: size.height * 0.003),
                                Text(
                                  '${paidDeductions.length + unpaidDeductions.length} deductions',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 12,
                                    fontFamily: 'Outfit-Regular',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    )
                    : null,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStat(
    String label,
    String value,
    IconData icon,
    Color color,
    Size size,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size.width * 0.02,
        vertical: size.height * 0.008,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(size.width * 0.015),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: size.width * 0.04),
          SizedBox(width: size.width * 0.01),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 10,
                    fontFamily: 'Outfit-Regular',
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontFamily: 'Outfit-SemiBold',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateFilterSection(Size size) {
    return Container(
      padding: EdgeInsets.all(size.width * 0.03),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size.width * 0.025),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filter by Date Range',
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-SemiBold',
              color: AppColors.darkGreen,
            ),
          ),
          SizedBox(height: size.height * 0.01),
          InkWell(
            onTap: () {
              setState(() => _isPickerVisible = !_isPickerVisible);
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.03,
                vertical: size.height * 0.015,
              ),
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(size.width * 0.025),
                border: Border.all(
                  color:
                      _isPickerVisible
                          ? AppColors.darkGreen
                          : AppColors.neutralBeige,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _hasSelectedRange ? _dateRangeText : 'Select date range',
                      style: TextStyle(
                        fontSize: 14,
                        color:
                            _hasSelectedRange ? Colors.black : AppColors.gray,
                        fontFamily: 'Outfit-Regular',
                      ),
                    ),
                  ),
                  Icon(
                    _isPickerVisible
                        ? Icons.keyboard_arrow_up
                        : Icons.calendar_today_outlined,
                    size: size.width * 0.05,
                    color: AppColors.darkGreen,
                  ),
                ],
              ),
            ),
          ),
          if (_isPickerVisible) ...[
            SizedBox(height: size.height * 0.015),
            Container(
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(size.width * 0.025),
                border: Border.all(color: AppColors.neutralBeige),
              ),
              child: Theme(
                data: Theme.of(context).copyWith(
                  textTheme: Theme.of(context).textTheme.copyWith(
                    bodyLarge: TextStyle(
                      fontFamily: 'Outfit-Regular',
                      fontSize: 14,
                      color: Colors.black,
                    ),
                    bodyMedium: TextStyle(
                      fontFamily: 'Outfit-Regular',
                      fontSize: 12,
                      color: Colors.black,
                    ),
                    bodySmall: TextStyle(
                      fontFamily: 'Outfit-Regular',
                      fontSize: 10,
                      color: AppColors.gray,
                    ),
                    headlineSmall: TextStyle(
                      fontFamily: 'Outfit-SemiBold',
                      fontSize: 16,
                      color: AppColors.darkGreen,
                    ),
                    titleMedium: TextStyle(
                      fontFamily: 'Outfit-Medium',
                      fontSize: 14,
                      color: AppColors.darkGreen,
                    ),
                  ),
                ),
                child: SfDateRangePicker(
                  controller: _datePickerController,
                  selectionMode: DateRangePickerSelectionMode.range,
                  view: DateRangePickerView.month,
                  maxDate: DateTime.now(),
                  backgroundColor: AppColors.cream,
                  selectionColor: AppColors.darkGreen,
                  rangeSelectionColor: AppColors.lightGreen.withOpacity(0.3),
                  startRangeSelectionColor: AppColors.darkGreen,
                  endRangeSelectionColor: AppColors.darkGreen,
                  todayHighlightColor: AppColors.mediumGreen,
                  headerStyle: DateRangePickerHeaderStyle(
                    textStyle: TextStyle(
                      fontFamily: 'Outfit-SemiBold',
                      fontSize: 16,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  monthViewSettings: DateRangePickerMonthViewSettings(
                    viewHeaderStyle: DateRangePickerViewHeaderStyle(
                      textStyle: TextStyle(
                        fontFamily: 'Outfit-Medium',
                        fontSize: 12,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                  monthCellStyle: DateRangePickerMonthCellStyle(
                    textStyle: TextStyle(
                      fontFamily: 'Outfit-Regular',
                      fontSize: 14,
                      color: Colors.black,
                    ),
                    todayTextStyle: TextStyle(
                      fontFamily: 'Outfit-SemiBold',
                      fontSize: 14,
                      color: AppColors.mediumGreen,
                    ),
                    leadingDatesTextStyle: TextStyle(
                      fontFamily: 'Outfit-Regular',
                      fontSize: 14,
                      color: AppColors.gray,
                    ),
                    trailingDatesTextStyle: TextStyle(
                      fontFamily: 'Outfit-Regular',
                      fontSize: 14,
                      color: AppColors.gray,
                    ),
                  ),
                  onSelectionChanged: (args) {
                    if (args.value is PickerDateRange) {
                      _updateDateRangeText(args.value);
                    }
                  },
                ),
              ),
            ),
            SizedBox(height: size.height * 0.015),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _clearDateFilter,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.darkGreen),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(size.width * 0.025),
                      ),
                    ),
                    child: Text(
                      'Clear',
                      style: TextStyle(
                        color: AppColors.darkGreen,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                  ),
                ),
                SizedBox(width: size.width * 0.03),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _fetchPaymentData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(size.width * 0.025),
                      ),
                    ),
                    child: Text(
                      'Apply Filter',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTransactionList(
    List<Map<String, dynamic>> transactions,
    Size size,
    String transactionType,
  ) {
    if (transactions.isEmpty) {
      return _buildEmptyState(transactionType, size);
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: AlwaysScrollableScrollPhysics(),
      itemCount: transactions.length,
      separatorBuilder:
          (context, index) => SizedBox(height: size.height * 0.008),
      itemBuilder: (context, index) {
        return _buildTransactionCard(
          transactions[index],
          size,
          transactionType.toLowerCase(),
        );
      },
    );
  }

  Widget _buildTransactionCard(
    Map<String, dynamic> transaction,
    Size size,
    String arrayType,
  ) {
    final isRefund =
        transaction['status']?.toString().toLowerCase().contains('refund') ??
        false;
    final isTip = transaction['type']?.toString().toLowerCase() == 'tip';

    print(transaction);

    return Container(
      padding: EdgeInsets.all(size.width * 0.03),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size.width * 0.025),
        border: Border.all(color: AppColors.neutralBeige, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: size.width * 0.1,
            height: size.width * 0.1,
            decoration: BoxDecoration(
              color: AppColors.lightGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(size.width * 0.015),
            ),
            child: Icon(
              isTip
                  ? Icons.monetization_on
                  : (isRefund ? Icons.refresh : Icons.eco),
              color: AppColors.darkGreen,
              size: size.width * 0.05,
            ),
          ),
          SizedBox(width: size.width * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction['appointment_no'] != null
                      ? 'Appointment # ${transaction['appointment_no']}'
                      : transaction['appointment_id'] != null
                      ? 'Transaction #${transaction['appointment_id'].toString().substring(0, 8)}...'
                      : 'Transaction #${transaction['_id'].toString().substring(0, 8)}...',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-SemiBold',
                    color: AppColors.darkGreen,
                  ),
                ),
                SizedBox(height: size.height * 0.003),
                Text(
                  _getTransactionDescription(transaction),
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'Outfit-Regular',
                    color: AppColors.gray,
                  ),
                ),
                SizedBox(height: size.height * 0.005),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: size.width * 0.02,
                    vertical: size.height * 0.003,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.darkGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(size.width * 0.01),
                  ),
                  child: Text(
                    transaction['date'],
                    style: TextStyle(
                      color: AppColors.darkGreen,
                      fontSize: 10,
                      fontFamily: 'Outfit-Medium',
                    ),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${transaction['sitter_percentage'].toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Unbounded-SemiBold',
                  color: AppColors.darkGreen,
                ),
              ),
              SizedBox(height: size.height * 0.003),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.015,
                  vertical: size.height * 0.002,
                ),
                decoration: BoxDecoration(
                  color: _getStatusColor(
                    transaction,
                    arrayType,
                  ).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(size.width * 0.008),
                ),
                child: Text(
                  _getStatusText(transaction, arrayType),
                  style: TextStyle(
                    color: _getStatusColor(transaction, arrayType),
                    fontSize: 9,
                    fontFamily: 'Outfit-Medium',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeductionsList(Size size) {
    List<Map<String, dynamic>> allDeductions = [
      ...paidDeductions,
      ...unpaidDeductions,
    ];

    if (allDeductions.isEmpty) {
      return _buildDeductionEmptyState(size);
    }

    // Sort deductions by date (newest first)
    allDeductions.sort((a, b) => b['createdAt'].compareTo(a['createdAt']));

    return ListView.separated(
      shrinkWrap: true,
      physics: AlwaysScrollableScrollPhysics(),
      itemCount: allDeductions.length,
      separatorBuilder:
          (context, index) => SizedBox(height: size.height * 0.008),
      itemBuilder: (context, index) {
        return _buildDeductionCard(allDeductions[index], size);
      },
    );
  }

  Widget _buildDeductionCard(Map<String, dynamic> deduction, Size size) {
    print(deduction);
    return Container(
      padding: EdgeInsets.all(size.width * 0.03),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size.width * 0.025),
        border: Border.all(color: Colors.red.shade100, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: size.width * 0.1,
            height: size.width * 0.1,
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(size.width * 0.015),
            ),
            child: Icon(
              Icons.remove_circle,
              color: Colors.red.shade600,
              size: size.width * 0.05,
            ),
          ),
          SizedBox(width: size.width * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deduction['appointment_id'] != null
                      ? 'Appointment #${_getAppointmentId(deduction['appointment_id'])}'
                      : 'Deduction #${deduction['_id'].toString().substring(0, 8)}...',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-SemiBold',
                    color: Colors.red.shade700,
                  ),
                ),
                SizedBox(height: size.height * 0.003),
                Text(
                  _getDeductionDescription(deduction),
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'Outfit-Regular',
                    color: AppColors.gray,
                  ),
                ),
                SizedBox(height: size.height * 0.005),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: size.width * 0.02,
                    vertical: size.height * 0.003,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(size.width * 0.01),
                  ),
                  child: Text(
                    deduction['date'],
                    style: TextStyle(
                      color: Colors.red.shade700,
                      fontSize: 10,
                      fontFamily: 'Outfit-Medium',
                    ),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '-\$${deduction['amount'].toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Unbounded-SemiBold',
                  color: Colors.red.shade700,
                ),
              ),
              SizedBox(height: size.height * 0.003),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.015,
                  vertical: size.height * 0.002,
                ),
                decoration: BoxDecoration(
                  color: _getDeductionStatusColor(deduction).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(size.width * 0.008),
                ),
                child: Text(
                  _getDeductionStatusText(deduction),
                  style: TextStyle(
                    color: _getDeductionStatusColor(deduction),
                    fontSize: 9,
                    fontFamily: 'Outfit-Medium',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeductionEmptyState(Size size) {
    return Center(
      child: Container(
        height: size.height * 0.3,
        padding: EdgeInsets.all(size.width * 0.06),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: size.width * 0.15,
              height: size.width * 0.15,
              decoration: BoxDecoration(
                color: AppColors.lightGreen.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle_outline,
                size: size.width * 0.08,
                color: AppColors.mediumGreen,
              ),
            ),
            SizedBox(height: size.height * 0.02),
            Text(
              "No deductions",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Unbounded-SemiBold',
                color: AppColors.darkGreen,
              ),
            ),
            SizedBox(height: size.height * 0.008),
            Text(
              !_hasSelectedRange
                  ? "Great! You haven't incurred any deductions for rescheduling or cancelling appointments."
                  : "No deductions found for the selected date range.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'Outfit-Regular',
                color: AppColors.gray,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String status, Size size) {
    IconData icon =
        status == 'PAID' ? Icons.check_circle_outline : Icons.pending_outlined;
    String displayStatus = status.toLowerCase();

    return Center(
      child: Container(
        height: size.height * 0.3,
        padding: EdgeInsets.all(size.width * 0.06),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: size.width * 0.15,
              height: size.width * 0.15,
              decoration: BoxDecoration(
                color: AppColors.lightGreen.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: size.width * 0.08,
                color: AppColors.mediumGreen,
              ),
            ),
            SizedBox(height: size.height * 0.02),
            Text(
              "No $displayStatus transactions",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Unbounded-SemiBold',
                color: AppColors.darkGreen,
              ),
            ),
            SizedBox(height: size.height * 0.008),
            Text(
              !_hasSelectedRange
                  ? "Complete appointments to see your $displayStatus transactions!"
                  : "No $displayStatus transactions found for the selected date range.\nTry selecting a different date range.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'Outfit-Regular',
                color: AppColors.gray,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
