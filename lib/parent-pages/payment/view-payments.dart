import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:intl/intl.dart';

class ViewPayments extends StatefulWidget {
  @override
  State<ViewPayments> createState() => _ViewPaymentsState();
}

class _ViewPaymentsState extends State<ViewPayments> {
  final DateRangePickerController _datePickerController =
      DateRangePickerController();
  bool _isPickerVisible = false;
  DateTimeRange _selectedDateRange = DateTimeRange(
    start: DateTime(2025, 3, 1),
    end: DateTime(2025, 3, 20),
  );
  String _dateRangeText = 'Mar 1 - Mar 20, 2025';
  bool _hasSelectedRange = false;

  @override
  void initState() {
    super.initState();
    _datePickerController.selectedRange = PickerDateRange(
      _selectedDateRange.start,
      _selectedDateRange.end,
    );
    _datePickerController.displayDate = DateTime(2025, 3, 1);
  }

  void _updateDateRangeText(PickerDateRange range) {
    if (range.startDate != null && range.endDate != null) {
      final DateFormat formatter = DateFormat('MMM d');
      final String startText = formatter.format(range.startDate!);
      final String endText = formatter.format(range.endDate!);
      final String yearText = DateFormat(', yyyy').format(range.endDate!);

      setState(() {
        _dateRangeText = '$startText - $endText$yearText';
        _selectedDateRange = DateTimeRange(
          start: range.startDate!,
          end: range.endDate!,
        );
        _hasSelectedRange = true;
      });
    } else if (range.startDate != null) {
      final DateFormat formatter = DateFormat('MMM d, yyyy');
      setState(() {
        _dateRangeText = formatter.format(range.startDate!);
        _selectedDateRange = DateTimeRange(
          start: range.startDate!,
          end: range.startDate!,
        );
        _hasSelectedRange = true;
      });
    }
  }

  void _fetchPaymentData() {
    setState(() {
      _isPickerVisible = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;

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
        backgroundColor: Colors.green[900],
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
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            InkWell(
              onTap: () {
                setState(() {
                  _isPickerVisible = !_isPickerVisible;
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(screenWidth * 0.035),
                  border: Border.all(
                    color: AppColors.darkGreen,
                    width: screenWidth * 0.003,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.03,
                    vertical: screenHeight * 0.02,
                  ),
                  child: Row(
                    children: [
                      Text(
                        _hasSelectedRange
                            ? _dateRangeText
                            : 'Select date range',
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
            ),
            if (_isPickerVisible)
              Column(
                children: [
                  Container(
                    margin: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cream,
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: SfDateRangePicker(
                      controller: _datePickerController,
                      backgroundColor: AppColors.cream,
                      view: DateRangePickerView.month,
                      selectionMode: DateRangePickerSelectionMode.range,
                      headerHeight: screenHeight * 0.07,
                      headerStyle: DateRangePickerHeaderStyle(
                        backgroundColor: AppColors.cream,
                        textAlign: TextAlign.center,
                        textStyle: TextStyle(
                          fontSize: 22,
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      monthViewSettings: DateRangePickerMonthViewSettings(
                        viewHeaderHeight: screenHeight * 0.06,
                        viewHeaderStyle: DateRangePickerViewHeaderStyle(
                          backgroundColor: AppColors.cream,
                          textStyle: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                            fontFamily: 'Outfit',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        dayFormat: 'EE',
                      ),
                      monthCellStyle: DateRangePickerMonthCellStyle(
                        textStyle: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                        disabledDatesTextStyle: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w400,
                          color: Colors.grey[400],
                        ),
                        todayTextStyle: const TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                        cellDecoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        todayCellDecoration: BoxDecoration(
                          color: Colors.transparent,
                          border: Border.all(
                            color: AppColors.darkGreen,
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      startRangeSelectionColor: AppColors.darkGreen,
                      endRangeSelectionColor: AppColors.darkGreen,
                      rangeSelectionColor: AppColors.lightGreen.withOpacity(
                        0.3,
                      ),
                      selectionTextStyle: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                      rangeTextStyle: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.w400,
                        color: Colors.black,
                      ),
                      selectionShape: DateRangePickerSelectionShape.circle,
                      selectionRadius: screenWidth * 0.05,
                      showNavigationArrow: true,
                      allowViewNavigation: true,
                      onSelectionChanged: (
                        DateRangePickerSelectionChangedArgs args,
                      ) {
                        if (args.value is PickerDateRange) {
                          _updateDateRangeText(args.value);
                        }
                      },
                      onViewChanged: (DateRangePickerViewChangedArgs args) {},
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Container(
                    margin: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                    ),
                    child: ElevatedButton(
                      onPressed: _fetchPaymentData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButton,
                        foregroundColor: Colors.white,
                        minimumSize: Size(double.infinity, screenHeight * 0.06),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.03,
                          ),
                        ),
                      ),
                      child: Text(
                        'Apply',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // SizedBox(
                  //   height:
                  //       _isPickerVisible
                  //           ? screenHeight * 0.05
                  //           : screenHeight * 0,
                  // ),
                  Image.asset(
                    'assets/images/plant.png',
                    width: screenWidth * 0.6,
                  ),
                  SizedBox(height: screenHeight * 0.03),
                  Text(
                    _hasSelectedRange && !_isPickerVisible
                        ? "No payments found between\n${DateFormat('MMM d').format(_selectedDateRange.start)} and ${DateFormat('MMM d, yyyy').format(_selectedDateRange.end)}"
                        : "You haven't made any \npayments yet",
                    style: TextStyle(
                      fontSize:
                          _hasSelectedRange && !_isPickerVisible ? 18 : 20,
                      fontFamily:
                          _hasSelectedRange && !_isPickerVisible
                              ? 'Unbounded-Bold'
                              : 'Unbounded-Bold',
                      color:
                          _hasSelectedRange && !_isPickerVisible
                              ? AppColors.mediumGreen
                              : AppColors.mediumGreen,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
