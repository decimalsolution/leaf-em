import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:intl/intl.dart';
import 'package:leaf_em/services/transaction_service.dart';

class Payment {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final String status;
  final String? transactionId;
  final String? appointmentId;

  Payment({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.status,
    this.transactionId,
    this.appointmentId,
  });
}

class ViewPayments extends StatefulWidget {
  const ViewPayments({super.key});

  @override
  State<ViewPayments> createState() => _ViewPaymentsState();
}

class _ViewPaymentsState extends State<ViewPayments>
    with SingleTickerProviderStateMixin {
  final TransactionService _transactionService = TransactionService();
  final DateRangePickerController _datePickerController =
      DateRangePickerController();
  bool _isPickerVisible = false;
  late DateTimeRange _selectedDateRange;
  late String _dateRangeText;
  bool _hasSelectedRange = true;
  late TabController _tabController;

  List<Payment> allPayments = [];
  List<Payment> filteredPayments = [];
  bool isLoading = true;
  String? errorMessage;
  double apiTotalAmount = 0.0;

  @override
  void initState() {
    super.initState();
    _initializeDateRange();
    _tabController = TabController(length: 2, vsync: this);
    _datePickerController.selectedRange = PickerDateRange(
      _selectedDateRange.start,
      _selectedDateRange.end,
    );
    _datePickerController.displayDate = _selectedDateRange.start;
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

  Future<void> _fetchTransactions() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await _transactionService.fetchTransactions();

      if (result['success']) {
        final data = result['data'];
        print(data);
        final transactions = data['transactions'] as List<dynamic>;
        apiTotalAmount = (data['total'] ?? 0).toDouble();

        // Map API response to Payment objects
        allPayments =
            transactions.map((transaction) {
              final createdAt = DateTime.parse(transaction['created_at']);

              // Determine status based on transaction data
              String status = 'PAID'; // Default
              final transactionStatus =
                  transaction['status']?.toString().toUpperCase() ?? '';
              final paymentStatus =
                  transaction['payment_status']?.toString().toUpperCase() ?? '';

              if (transactionStatus.contains('REFUND') ||
                  paymentStatus.contains('REFUND')) {
                status = 'REFUNDED';
              } else if (transactionStatus.contains('FAILED') ||
                  paymentStatus.contains('FAILED')) {
                status = 'FAILED';
              } else if (transactionStatus == 'PAID') {
                status = 'PAID';
              } else if (paymentStatus == 'UNPAID' &&
                  transactionStatus != 'PAID') {
                status = 'PENDING';
              }

              return Payment(
                id: transaction['_id'] ?? transaction['id'],
                title:
                    transaction['appointment_id'] != null
                        ? 'Appointment #${transaction['appointment_id'].toString().substring(0, 8)}...'
                        : 'Transaction #${transaction['transaction_id']?.toString().substring(0, 8) ?? 'N/A'}...',
                amount: (transaction['amount_received'] ?? 0).toDouble(),
                date: createdAt,
                status: status,
                transactionId: transaction['transaction_id'],
                appointmentId: transaction['appointment_id'],
              );
            }).toList();

        _filterPayments();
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
    _filterPayments();
  }

  void _filterPayments() {
    final start = _selectedDateRange.start;
    final end = _selectedDateRange.end;
    filteredPayments =
        allPayments.where((payment) {
          return payment.date.isAfter(
                start.subtract(const Duration(days: 1)),
              ) &&
              payment.date.isBefore(end.add(const Duration(days: 1)));
        }).toList();
  }

  List<Payment> _getPaymentsByStatus(String status) {
    return filteredPayments
        .where((payment) => payment.status == status)
        .toList();
  }

  double get totalAmount {
    return filteredPayments.fold(0.0, (sum, payment) => sum + payment.amount);
  }

  double get totalPaidAmount {
    return _getPaymentsByStatus(
      'PAID',
    ).fold(0.0, (sum, payment) => sum + payment.amount);
  }

  double get totalRefundedAmount {
    return _getPaymentsByStatus(
      'REFUNDED',
    ).fold(0.0, (sum, payment) => sum + payment.amount);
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
                  Icons.payment,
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
                  'Total Payments',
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
            'Payment Summary',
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
                          Icons.refresh,
                          color: AppColors.lightGreen,
                          size: size.width * 0.035,
                        ),
                        SizedBox(width: size.width * 0.015),
                        Text(
                          'Refunded: \$${totalRefundedAmount.toStringAsFixed(2)}',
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
                '${filteredPayments.length} transactions',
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
                    onPressed: () {
                      setState(() {
                        _isPickerVisible = false;
                        _hasSelectedRange = false;
                        _dateRangeText = 'Select date range';
                        filteredPayments = List.from(allPayments);
                      });
                    },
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

  Widget _buildPaymentCard(Payment payment, Size size) {
    bool isPaid = payment.status == 'PAID';
    bool isRefunded = payment.status == 'REFUNDED';
    bool isFailed = payment.status == 'FAILED';
    bool isPending = payment.status == 'PENDING';

    Color statusColor = AppColors.darkGreen;
    Color iconColor = AppColors.darkGreen;
    IconData icon = Icons.payment;

    if (isPaid) {
      statusColor = AppColors.darkGreen;
      iconColor = AppColors.darkGreen;
      icon = Icons.payment;
    } else if (isRefunded) {
      statusColor = AppColors.mediumGreen;
      iconColor = AppColors.mediumGreen;
      icon = Icons.refresh;
    } else if (isFailed) {
      statusColor = Colors.red;
      iconColor = Colors.red;
      icon = Icons.error_outline;
    } else if (isPending) {
      statusColor = Colors.orange;
      iconColor = Colors.orange;
      icon = Icons.pending;
    }

    return Container(
      margin: EdgeInsets.only(bottom: size.height * 0.008),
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
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(size.width * 0.015),
            ),
            child: Icon(icon, color: iconColor, size: size.width * 0.05),
          ),
          SizedBox(width: size.width * 0.03),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payment.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-SemiBold',
                    color: AppColors.darkGreen,
                  ),
                ),
                SizedBox(height: size.height * 0.003),
                Text(
                  _getPaymentDescription(payment.status),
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
                    DateFormat('MMM d, yyyy').format(payment.date),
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

          // Amount and Status
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${payment.amount.toStringAsFixed(2)}',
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
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(size.width * 0.008),
                ),
                child: Text(
                  payment.status,
                  style: TextStyle(
                    color: statusColor,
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

  String _getPaymentDescription(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
        return 'Plant care service payment';
      case 'REFUNDED':
        return 'Plant care service refund';
      case 'FAILED':
        return 'Payment failed - contact support';
      case 'PENDING':
        return 'Payment pending - processing';
      default:
        return 'Plant care service transaction';
    }
  }

  Widget _buildEmptyState(String status, Size size) {
    String displayStatus = _getDisplayStatus(status);
    IconData icon =
        status == 'PAID' ? Icons.payment_outlined : Icons.refresh_outlined;

    return Container(
      padding: EdgeInsets.all(size.width * 0.06),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: size.height * 0.025),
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
            "No $displayStatus payments found",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontFamily: 'Unbounded-SemiBold',
              color: AppColors.darkGreen,
            ),
          ),
          SizedBox(height: size.height * 0.008),
          Text(
            _hasSelectedRange
                ? "No $displayStatus payments found for the selected date range.\nTry selecting a different date range."
                : "Complete appointments to see your $displayStatus payments here!",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Outfit-Regular',
              color: AppColors.gray,
              height: 1.3,
            ),
          ),
          SizedBox(height: size.height * 0.025),
        ],
      ),
    );
  }

  String _getDisplayStatus(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
        return 'paid';
      case 'REFUNDED':
        return 'refunded';
      case 'FAILED':
        return 'failed';
      case 'PENDING':
        return 'pending';
      default:
        return status.toLowerCase();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: size.width * -0.03,
        elevation: 0,
        backgroundColor: AppColors.darkGreen,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: size.width * 0.05,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'View Payments',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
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
                      'Loading payments...',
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
                      'Error Loading Payments',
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
                                Tab(text: 'Refunded'),
                              ],
                            ),
                            Container(
                              height: size.height * 0.4,
                              padding: EdgeInsets.all(size.width * 0.03),
                              child: TabBarView(
                                controller: _tabController,
                                children: [
                                  _buildPaymentList('PAID', size),
                                  _buildPaymentList('REFUNDED', size),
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

  Widget _buildPaymentList(String status, Size size) {
    final payments = _getPaymentsByStatus(status);

    if (payments.isEmpty) {
      return _buildEmptyState(status, size);
    }

    return ListView.builder(
      itemCount: payments.length,
      itemBuilder: (context, index) {
        return _buildPaymentCard(payments[index], size);
      },
    );
  }
}
