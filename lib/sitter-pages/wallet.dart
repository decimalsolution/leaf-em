import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';
import 'package:leaf_em/app-colors.dart';

class Wallet extends StatefulWidget {
  const Wallet({super.key});

  @override
  _WalletState createState() => _WalletState();
}

class _WalletState extends State<Wallet> {
  TextEditingController dateController = TextEditingController();
  List<Map<String, dynamic>> filteredEarnings = [];
  final List<Map<String, dynamic>> earnings = [
    {'appointmentNo': 72, 'date': '06-12-2025', 'amount': 8.80},
    {'appointmentNo': 62, 'date': '06-11-2025', 'amount': 8.00},
    {'appointmentNo': 55, 'date': '06-10-2025', 'amount': 5.00},
    {'appointmentNo': 44, 'date': '06-09-2025', 'amount': 0.50},
    {'appointmentNo': 33, 'date': '06-08-2025', 'amount': 0.75},
  ];

  @override
  void initState() {
    super.initState();
    filteredEarnings = List.from(earnings);
  }

  double get totalEarnings {
    return filteredEarnings.fold(
      0.0,
      (sum, earning) => sum + earning['amount'],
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
            earnings.where((earning) {
              DateTime earningDate = DateFormat(
                'MM-dd-yyyy',
              ).parse(earning['date']);
              return DateFormat('yyyy-MM-dd').format(earningDate) ==
                  dateController.text;
            }).toList();
      });
    }
  }

  void _clearDateFilter() {
    setState(() {
      dateController.clear();
      filteredEarnings = List.from(earnings);
    });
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
        title: Text(
          'Earnings',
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
                  'Appointment #${earning['appointmentNo']}',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-SemiBold',
                    color: AppColors.darkGreen,
                  ),
                ),
                SizedBox(height: size.height * 0.003),
                Text(
                  'Plant care service completed',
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
                  color: AppColors.lightGreen.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(size.width * 0.008),
                ),
                child: Text(
                  'Completed',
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

  Widget _buildEmptyState(Size size) {
    return Container(
      padding: EdgeInsets.all(size.width * 0.06),
      child: Column(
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
          SizedBox(height: size.height * 0.025),
        ],
      ),
    );
  }
}
