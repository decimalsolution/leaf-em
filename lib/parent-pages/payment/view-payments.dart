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

  Widget _buildPaymentCard(
    Payment payment,
    double screenWidth,
    double screenHeight,
  ) {
    return Card(
      margin: EdgeInsets.symmetric(
        vertical: screenHeight * 0.02,
        horizontal: screenWidth * 0.01,
      ),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
      ),
      elevation: 2,
      child: ListTile(
        contentPadding: EdgeInsets.all(screenWidth * 0.03),
        title: Text(
          payment.title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: 'Outfit',
          ),
        ),
        subtitle: Text(
          DateFormat('MMM d, yyyy').format(payment.date),
          style: TextStyle(fontFamily: 'Outfit'),
        ),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '\$${payment.amount.toStringAsFixed(2)}',
              style: TextStyle(
                color:
                    payment.status == 'Paid'
                        ? AppColors.darkGreen
                        : AppColors.coral,
                fontWeight: FontWeight.bold,
                fontFamily: 'Outfit',
                fontSize: 16,
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color:
                    payment.status == 'Paid'
                        ? AppColors.darkGreen.withOpacity(0.1)
                        : AppColors.coral.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      payment.status == 'Paid'
                          ? AppColors.darkGreen
                          : AppColors.coral,
                ),
              ),
              child: Text(
                payment.status,
                style: TextStyle(
                  color:
                      payment.status == 'Paid'
                          ? AppColors.darkGreen
                          : AppColors.coral,
                  fontFamily: 'Outfit',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            // Text(
            //   payment.status,
            //   style: TextStyle(
            //     color:
            //         payment.status == 'Paid'
            //             ? AppColors.darkGreen
            //             : AppColors.coral,
            //     fontFamily: 'Outfit',
            //     fontSize: 14,
            //   ),
            // ),
          ],
        ),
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
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: screenWidth * -0.03,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: screenWidth * 0.05,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: AppColors.darkGreen,
        title: const Text(
          'View Payments',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: Column(
          children: [
            InkWell(
              onTap: () {
                setState(() => _isPickerVisible = !_isPickerVisible);
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(screenWidth * 0.03),
                  border: Border.all(
                    color: AppColors.darkGreen,
                    width: screenWidth * 0.003,
                  ),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.012,
                ),
                child: Row(
                  children: [
                    Text(
                      _hasSelectedRange ? _dateRangeText : 'Select date range',
                      style: TextStyle(
                        fontSize: 18,
                        color:
                            _hasSelectedRange ? Colors.black : AppColors.gray,
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Spacer(),
                    Icon(
                      Icons.calendar_today_outlined,
                      size: screenWidth * 0.065,
                      color: AppColors.darkGreen,
                    ),
                  ],
                ),
              ),
            ),
            if (_isPickerVisible)
              Column(
                children: [
                  Container(
                    margin: EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.cream,
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    ),
                    child: SfDateRangePicker(
                      controller: _datePickerController,
                      selectionMode: DateRangePickerSelectionMode.range,
                      view: DateRangePickerView.month,
                      backgroundColor: AppColors.neutralBeige,
                      // rangeSelectionColor: AppColors.lightGreen,
                      onSelectionChanged: (args) {
                        if (args.value is PickerDateRange) {
                          _updateDateRangeText(args.value);
                        }
                      },
                    ),
                  ),
                  CustomButton(text: 'Apply', onPressed: _fetchPaymentData),
                ],
              ),
            SizedBox(height: screenHeight * 0.02),
            TabBar(
              controller: _tabController,
              indicatorColor: AppColors.darkGreen,
              labelColor: AppColors.darkGreen,
              unselectedLabelColor: Colors.grey,
              labelStyle: TextStyle(fontFamily: 'Outfit', fontSize: 16),
              tabs: const [Tab(text: 'Paid'), Tab(text: 'Refunded')],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildPaymentList('Paid', screenWidth, screenHeight),
                  _buildPaymentList('Refunded', screenWidth, screenHeight),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentList(
    String status,
    double screenWidth,
    double screenHeight,
  ) {
    final payments = _getPaymentsByStatus(status);
    if (payments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/plants.png',
              height: screenHeight * 0.3,
              width: screenWidth * 0.8,
            ),
            SizedBox(height: screenHeight * 0.01),
            Text(
              'No $status payments found.',
              style: TextStyle(
                fontSize: 20,
                fontFamily: 'Unbounded-Bold',
                color: AppColors.mediumGreen,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: payments.length,
      itemBuilder: (context, index) {
        return _buildPaymentCard(payments[index], screenWidth, screenWidth);
      },
    );
  }
}
