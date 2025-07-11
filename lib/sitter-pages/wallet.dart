import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/services/transaction_service.dart';
import 'package:leaf_em/utils/page_lifecycle_mixin.dart';

class Wallet extends StatefulWidget {
  final bool showBackChevron;
  const Wallet({super.key, this.showBackChevron = true});

  @override
  _WalletState createState() => _WalletState();
}

class _WalletState extends State<Wallet>
    with SingleTickerProviderStateMixin, PageLifecycleMixin<Wallet> {
  final TransactionService _transactionService = TransactionService();
  TextEditingController dateController = TextEditingController();
  List<Map<String, dynamic>> paidTransactions = [];
  List<Map<String, dynamic>> unpaidTransactions = [];
  bool isLoading = true;
  String? errorMessage;
  double totalAmount = 0.0;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Only fetch transactions if the page is active
    if (shouldMakeApiCalls()) {
      _fetchTransactions();
    }
  }

  @override
  void onPageActive() {
    super.onPageActive();
    // Fetch fresh data when page becomes active
    if (mounted) {
      _fetchTransactions();
    }
  }

  @override
  void onPageInactive() {
    super.onPageInactive();
    // Could implement cleanup here if needed
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchTransactions() async {
    if (!shouldMakeApiCalls()) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await _transactionService.fetchTransactions();

      if (result['success']) {
        final data = result['data'];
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
        errorMessage = result['message'] ?? 'Failed to fetch transactions';
      }
    } catch (e) {
      errorMessage = 'An error occurred while fetching transactions';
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
          sum + (transaction['amount_received'] ?? 0).toDouble(),
    );
  }

  double get totalUnpaidAmount {
    return unpaidTransactions.fold(
      0.0,
      (sum, transaction) =>
          sum + (transaction['amount_received'] ?? 0).toDouble(),
    );
  }

  Future<void> _selectDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.darkGreen,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null && mounted) {
      setState(() {
        dateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
        final selectedDate = dateController.text;

        // Filter both paid and unpaid transactions
        paidTransactions =
            paidTransactions.where((transaction) {
              DateTime transactionDate = DateFormat(
                'MM-dd-yyyy',
              ).parse(transaction['date']);
              return DateFormat('yyyy-MM-dd').format(transactionDate) ==
                  selectedDate;
            }).toList();

        unpaidTransactions =
            unpaidTransactions.where((transaction) {
              DateTime transactionDate = DateFormat(
                'MM-dd-yyyy',
              ).parse(transaction['date']);
              return DateFormat('yyyy-MM-dd').format(transactionDate) ==
                  selectedDate;
            }).toList();
      });
    }
  }

  void _clearDateFilter() {
    if (!mounted) return;

    setState(() {
      dateController.clear();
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

  Color _getStatusColor(Map<String, dynamic> transaction) {
    final status = transaction['status']?.toString().toLowerCase() ?? '';
    final paymentStatus =
        transaction['payment_status']?.toString().toLowerCase() ?? '';

    if (status.contains('refund')) {
      return Colors.orange;
    } else if (status.contains('succeeded') || status.contains('paid')) {
      return AppColors.darkGreen;
    } else if (status.contains('failed') || status.contains('error')) {
      return Colors.red;
    } else if (paymentStatus == 'unpaid') {
      return Colors.orange;
    } else {
      return AppColors.mediumGreen;
    }
  }

  String _getStatusText(Map<String, dynamic> transaction) {
    final status = transaction['status']?.toString().toLowerCase() ?? '';
    final paymentStatus =
        transaction['payment_status']?.toString().toLowerCase() ?? '';

    if (status.contains('refund')) {
      return 'Refunded';
    } else if (status.contains('succeeded') || status.contains('paid')) {
      return 'Paid';
    } else if (status.contains('failed')) {
      return 'Failed';
    } else if (status.contains('error')) {
      return 'Error';
    } else if (paymentStatus == 'unpaid') {
      return 'Pending';
    } else {
      return status.toUpperCase();
    }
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

                      // Search Section
                      _buildSearchSection(size),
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
                        child: Column(
                          children: [
                            TabBar(
                              controller: _tabController,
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
                              ],
                            ),
                            Container(
                              height: size.height * 0.4,
                              padding: EdgeInsets.all(size.width * 0.03),
                              child: TabBarView(
                                controller: _tabController,
                                children: [
                                  _buildTransactionList(paidTransactions, size),
                                  _buildTransactionList(
                                    unpaidTransactions,
                                    size,
                                  ),
                                ],
                              ),
                            ),
                          ],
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
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.025,
                  vertical: size.width * 0.01,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(size.width * 0.04),
                ),
                child: Text(
                  'Total Balance',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontFamily: 'Outfit-Medium',
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: size.height * 0.015),
          Text(
            'Current Earnings',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
              fontFamily: 'Outfit-Regular',
            ),
          ),
          SizedBox(height: size.height * 0.003),
          Text(
            '\$${totalAmount.toStringAsFixed(2)}',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontFamily: 'Unbounded-Bold',
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: size.height * 0.015),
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
                  ],
                ),
              ),
              Text(
                '${paidTransactions.length + unpaidTransactions.length} transactions',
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
    );
  }

  Widget _buildSearchSection(Size size) {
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
            'Filter by Date',
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-SemiBold',
              color: AppColors.darkGreen,
            ),
          ),
          SizedBox(height: size.height * 0.01),
          TextField(
            controller: dateController,
            readOnly: true,
            onTap: _selectDate,
            style: TextStyle(
              color: Colors.black,
              fontSize: 14,
              fontFamily: 'Outfit-Regular',
            ),
            decoration: InputDecoration(
              hintText: "Select date to filter earnings",
              hintStyle: TextStyle(
                color: AppColors.gray,
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
              ),
              filled: true,
              fillColor: AppColors.cream,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(size.width * 0.025),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(size.width * 0.025),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(size.width * 0.025),
                borderSide: BorderSide(color: AppColors.darkGreen, width: 1.5),
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  dateController.text.isEmpty
                      ? Icons.calendar_today
                      : Icons.close,
                  color: AppColors.darkGreen,
                  size: size.width * 0.05,
                ),
                onPressed:
                    dateController.text.isEmpty
                        ? _selectDate
                        : _clearDateFilter,
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: size.width * 0.03,
                vertical: size.height * 0.015,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList(
    List<Map<String, dynamic>> transactions,
    Size size,
  ) {
    if (transactions.isEmpty) {
      return _buildEmptyState(
        _tabController.index == 0 ? 'PAID' : 'UNPAID',
        size,
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: AlwaysScrollableScrollPhysics(),
      itemCount: transactions.length,
      separatorBuilder:
          (context, index) => SizedBox(height: size.height * 0.008),
      itemBuilder: (context, index) {
        return _buildTransactionCard(transactions[index], size);
      },
    );
  }

  Widget _buildTransactionCard(Map<String, dynamic> transaction, Size size) {
    final isRefund =
        transaction['status']?.toString().toLowerCase().contains('refund') ??
        false;
    final isTip = transaction['type']?.toString().toLowerCase() == 'tip';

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
                  transaction['appointment_id'] != null
                      ? 'Appointment #${transaction['appointment_id'].toString().substring(0, 8)}...'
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
                '\$${transaction['amount_received'].toStringAsFixed(2)}',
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
                  color: _getStatusColor(transaction).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(size.width * 0.008),
                ),
                child: Text(
                  _getStatusText(transaction),
                  style: TextStyle(
                    color: _getStatusColor(transaction),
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
              dateController.text.isEmpty
                  ? "Complete appointments to see your $displayStatus transactions!"
                  : "No $displayStatus transactions found for the selected date.\nTry selecting a different date.",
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
