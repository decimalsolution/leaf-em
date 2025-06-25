import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:intl/intl.dart';

class Payment {
  final String title;
  final double amount;
  final DateTime date;
  final String status;

  Payment({
    required this.title,
    required this.amount,
    required this.date,
    required this.status,
  });
}

class ViewPayments extends StatefulWidget {
  const ViewPayments({super.key});

  @override
  State<ViewPayments> createState() => _ViewPaymentsState();
}

class _ViewPaymentsState extends State<ViewPayments>
    with SingleTickerProviderStateMixin {
  final DateRangePickerController _datePickerController =
      DateRangePickerController();
  bool _isPickerVisible = false;
  DateTimeRange _selectedDateRange = DateTimeRange(
    start: DateTime(2025, 5, 1),
    end: DateTime(2025, 5, 20),
  );
  String _dateRangeText = 'May 1 - May 20, 2025';
  bool _hasSelectedRange = true;
  late TabController _tabController;

  List<Payment> allPayments = [
    Payment(
      title: 'Appointment No. 121',
      amount: 45.00,
      date: DateTime(2025, 5, 5),
      status: 'Paid',
    ),
    Payment(
      title: 'Appointment No. 122',
      amount: 20.00,
      date: DateTime(2025, 5, 10),
      status: 'Refunded',
    ),
    Payment(
      title: 'Appointment No. 123',
      amount: 30.00,
      date: DateTime(2025, 5, 15),
      status: 'Paid',
    ),
  ];

  List<Payment> filteredPayments = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _datePickerController.selectedRange = PickerDateRange(
      _selectedDateRange.start,
      _selectedDateRange.end,
    );
    _datePickerController.displayDate = _selectedDateRange.start;
    _filterPayments();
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
      'Paid',
    ).fold(0.0, (sum, payment) => sum + payment.amount);
  }

  double get totalRefundedAmount {
    return _getPaymentsByStatus(
      'Refunded',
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
              child: SfDateRangePicker(
                controller: _datePickerController,
                selectionMode: DateRangePickerSelectionMode.range,
                view: DateRangePickerView.month,
                backgroundColor: AppColors.cream,
                onSelectionChanged: (args) {
                  if (args.value is PickerDateRange) {
                    _updateDateRangeText(args.value);
                  }
                },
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
    bool isPaid = payment.status == 'Paid';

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
              color:
                  isPaid
                      ? AppColors.lightGreen.withOpacity(0.1)
                      : AppColors.darkGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(size.width * 0.015),
            ),
            child: Icon(
              isPaid ? Icons.payment : Icons.refresh,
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
                  payment.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-SemiBold',
                    color: AppColors.darkGreen,
                  ),
                ),
                SizedBox(height: size.height * 0.003),
                Text(
                  'Plant care service ${isPaid ? 'payment' : 'refund'}',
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
                  color:
                      isPaid
                          ? AppColors.lightGreen.withOpacity(0.2)
                          : AppColors.darkGreen.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(size.width * 0.008),
                ),
                child: Text(
                  payment.status,
                  style: TextStyle(
                    color: AppColors.darkGreen,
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
              status == 'Paid'
                  ? Icons.payment_outlined
                  : Icons.refresh_outlined,
              size: size.width * 0.08,
              color: AppColors.mediumGreen,
            ),
          ),
          SizedBox(height: size.height * 0.02),
          Text(
            "No $status payments found",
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
                ? "No $status payments found for the selected date range.\nTry selecting a different date range."
                : "Complete appointments to see your $status payments here!",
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
      body: SingleChildScrollView(
        padding: EdgeInsets.all(size.width * 0.03),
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
                    tabs: const [Tab(text: 'Paid'), Tab(text: 'Refunded')],
                  ),
                  Container(
                    height: size.height * 0.4,
                    padding: EdgeInsets.all(size.width * 0.03),
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildPaymentList('Paid', size),
                        _buildPaymentList('Refunded', size),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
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
