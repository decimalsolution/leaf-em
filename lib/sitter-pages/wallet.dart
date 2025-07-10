import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/services/transaction_service.dart';

class Wallet extends StatefulWidget {
  final bool showBackChevron;
  const Wallet({super.key, this.showBackChevron = true});

  @override
  _WalletState createState() => _WalletState();
}

class _WalletState extends State<Wallet> {
  final TransactionService _transactionService = TransactionService();
  TextEditingController dateController = TextEditingController();
  List<Map<String, dynamic>> filteredEarnings = [];
  List<Map<String, dynamic>> allTransactions = [];
  bool isLoading = true;
  String? errorMessage;
  double totalAmount = 0.0;

  @override
  void initState() {
    super.initState();
    _fetchTransactions();
  }

  Future<void> _fetchTransactions() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await _transactionService.fetchTransactions();

      if (result['success']) {
        final data = result['data'];
        final transactions = data['transactions'] as List<dynamic>;
        totalAmount = (data['total'] ?? 0).toDouble();

        // Map API response to the expected format
        allTransactions =
            transactions.map((transaction) {
              final createdAt = DateTime.parse(transaction['created_at']);
              return {
                'id': transaction['_id'] ?? transaction['id'],
                'appointmentNo': transaction['appointment_id'] ?? 'N/A',
                'transactionId': transaction['transaction_id'],
                'date': DateFormat('MM-dd-yyyy').format(createdAt),
                'amount': (transaction['amount_received'] ?? 0).toDouble(),
                'status': transaction['status'] ?? 'UNKNOWN',
                'paymentStatus': transaction['payment_status'] ?? 'UNKNOWN',
                'createdAt': createdAt,
              };
            }).toList();

        filteredEarnings = List.from(allTransactions);
      } else {
        errorMessage = result['message'] ?? 'Failed to fetch transactions';
      }
    } catch (e) {
      errorMessage = 'An error occurred while fetching transactions';
    }

    setState(() {
      isLoading = false;
    });
  }

  double get totalEarnings {
    return filteredEarnings.fold(
      0.0,
      (sum, earning) => sum + (earning['amount'] ?? 0).toDouble(),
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

    if (pickedDate != null) {
      setState(() {
        dateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
        filteredEarnings =
            allTransactions.where((transaction) {
              DateTime transactionDate = DateFormat(
                'MM-dd-yyyy',
              ).parse(transaction['date']);
              return DateFormat('yyyy-MM-dd').format(transactionDate) ==
                  dateController.text;
            }).toList();
      });
    }
  }

  void _clearDateFilter() {
    setState(() {
      dateController.clear();
      filteredEarnings = List.from(allTransactions);
    });
  }

  String _getTransactionDescription(Map<String, dynamic> earning) {
    final status = earning['status']?.toString().toLowerCase() ?? '';
    final paymentStatus =
        earning['paymentStatus']?.toString().toLowerCase() ?? '';

    if (status.contains('paid') || paymentStatus.contains('paid')) {
      return 'Plant care service payment received';
    } else if (status.contains('pending')) {
      return 'Payment pending for plant care service';
    } else if (status.contains('failed')) {
      return 'Payment failed - please contact support';
    } else {
      return 'Plant care service transaction';
    }
  }

  Color _getStatusColor(String? status) {
    final statusLower = status?.toString().toLowerCase() ?? '';

    if (statusLower.contains('paid')) {
      return AppColors.darkGreen;
    } else if (statusLower.contains('pending')) {
      return Colors.orange;
    } else if (statusLower.contains('failed') ||
        statusLower.contains('error')) {
      return Colors.red;
    } else {
      return AppColors.mediumGreen;
    }
  }

  String _getStatusText(String? status) {
    final statusLower = status?.toString().toLowerCase() ?? '';

    if (statusLower.contains('paid')) {
      return 'Paid';
    } else if (statusLower.contains('pending')) {
      return 'Pending';
    } else if (statusLower.contains('failed')) {
      return 'Failed';
    } else if (statusLower.contains('error')) {
      return 'Error';
    } else {
      return status?.toString() ?? 'Unknown';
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

                      // Section Header
                      Row(
                        children: [
                          Text(
                            'Transaction History',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Unbounded-SemiBold',
                              color: AppColors.darkGreen,
                            ),
                          ),
                          Spacer(),
                          Text(
                            '${filteredEarnings.length} transactions',
                            style: TextStyle(
                              fontSize: 12,
                              fontFamily: 'Outfit-Regular',
                              color: AppColors.gray,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: size.height * 0.01),

                      // Earnings List
                      _buildEarningsList(size),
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
            '\$${totalEarnings.toStringAsFixed(2)}',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontFamily: 'Unbounded-Bold',
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: size.height * 0.008),
          Row(
            children: [
              Icon(
                Icons.trending_up,
                color: AppColors.lightGreen,
                size: size.width * 0.035,
              ),
              SizedBox(width: size.width * 0.015),
              Text(
                '${filteredEarnings.length} completed appointments',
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

  Widget _buildEarningsList(Size size) {
    if (filteredEarnings.isEmpty) {
      return _buildEmptyState(size);
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: filteredEarnings.length,
      separatorBuilder:
          (context, index) => SizedBox(height: size.height * 0.008),
      itemBuilder: (context, index) {
        final earning = filteredEarnings[index];
        return _buildEarningCard(earning, size);
      },
    );
  }

  Widget _buildEarningCard(Map<String, dynamic> earning, Size size) {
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
          // Icon Container
          Container(
            width: size.width * 0.1,
            height: size.width * 0.1,
            decoration: BoxDecoration(
              color: AppColors.lightGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(size.width * 0.015),
            ),
            child: Icon(
              Icons.eco,
              color: AppColors.darkGreen,
              size: size.width * 0.05,
            ),
          ),
          SizedBox(width: size.width * 0.03),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  earning['appointmentNo'] != null &&
                          earning['appointmentNo'] != 'N/A'
                      ? 'Appointment #${earning['appointmentNo'].toString().substring(0, 8)}...'
                      : 'Transaction #${earning['id'].toString().substring(0, 8)}...',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-SemiBold',
                    color: AppColors.darkGreen,
                  ),
                ),
                SizedBox(height: size.height * 0.003),
                Text(
                  _getTransactionDescription(earning),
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
                    earning['date'],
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

          // Amount
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${earning['amount'].toStringAsFixed(2)}',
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
                  color: _getStatusColor(earning['status']).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(size.width * 0.008),
                ),
                child: Text(
                  _getStatusText(earning['status']),
                  style: TextStyle(
                    color: _getStatusColor(earning['status']),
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

  Widget _buildEmptyState(Size size) {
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
                Icons.search_off,
                size: size.width * 0.08,
                color: AppColors.mediumGreen,
              ),
            ),
            SizedBox(height: size.height * 0.02),
            Text(
              "No earnings found",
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
                  ? "Complete appointments to start earning!"
                  : "No earnings found for the selected date.\nTry selecting a different date.",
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
