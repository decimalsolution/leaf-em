import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-summary.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:intl/intl.dart';

// ignore: must_be_immutable
class AppointmentDateTime extends StatefulWidget {
  const AppointmentDateTime({super.key});

  @override
  _AppointmentDateTimeState createState() => _AppointmentDateTimeState();
}

class _AppointmentDateTimeState extends State<AppointmentDateTime> {
  final DateRangePickerController _datePickerController =
      DateRangePickerController();
  bool _isPickerVisible = false;
  bool _isRecurring = false;
  DateTimeRange _selectedDateRange = DateTimeRange(
    start: DateTime.now(),
    end: DateTime.now().add(Duration(days: 1)),
  );
  String _dateRangeText = '';
  bool _hasSelectedRange = false;
  TimeOfDay _startTime = const TimeOfDay(hour: 12, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 23, minute: 0);

  @override
  void initState() {
    super.initState();
    _datePickerController.selectedRange = PickerDateRange(
      _selectedDateRange.start,
      _selectedDateRange.end,
    );
    _datePickerController.displayDate = DateTime.now();
    _updateDateRangeText(
      PickerDateRange(_selectedDateRange.start, _selectedDateRange.end),
    );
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

  Future<void> _selectStartTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
    );
    if (picked != null && picked != _startTime) {
      setState(() {
        _startTime = picked;
      });
    }
  }

  Future<void> _selectEndTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _endTime,
    );
    if (picked != null && picked != _endTime) {
      setState(() {
        _endTime = picked;
      });
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  void _applyDateRange() {
    setState(() {
      _isPickerVisible = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: screenWidth * -0.03,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.mediumGreen),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Date and Time",
          style: TextStyle(
            color: AppColors.mediumGreen,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.05,
          vertical: screenHeight * 0.02,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "When do you need a sitter?",
              style: TextStyle(
                color: AppColors.darkGreen,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: screenHeight * 0.015),
            Text(
              "Select Appointment Date Range",
              style: TextStyle(color: AppColors.darkGray, fontSize: 14),
            ),
            SizedBox(height: screenHeight * 0.01),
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
                        todayTextStyle: TextStyle(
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
                      minDate: DateTime.now(),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.2),
                    child: ElevatedButton(
                      onPressed: _applyDateRange,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButton,
                        foregroundColor: Colors.white,
                        minimumSize: Size(
                          double.infinity,
                          screenHeight * 0.035,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.06,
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
            SizedBox(height: screenHeight * 0.02),
            Text(
              "Do you have a preferred window when you’d like your sitter to arrive? If you don’t have a preference, just select the entire day.",
              style: TextStyle(color: AppColors.gray, fontSize: 14),
            ),
            SizedBox(height: screenHeight * 0.02),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Start Time",
                        style: TextStyle(
                          color: AppColors.darkGray,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      GestureDetector(
                        onTap: () => _selectStartTime(context),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.05,
                            vertical: screenHeight * 0.02,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.darkGreen),
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.025,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatTime(_startTime),
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                ),
                              ),
                              Icon(
                                Icons.keyboard_arrow_down_sharp,
                                color: AppColors.darkGray,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "End Time",
                        style: TextStyle(
                          color: AppColors.darkGray,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      GestureDetector(
                        onTap: () => _selectEndTime(context),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.05,
                            vertical: screenHeight * 0.02,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.darkGreen),
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.025,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatTime(_endTime),
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                ),
                              ),
                              Icon(
                                Icons.keyboard_arrow_down_sharp,
                                color: AppColors.darkGray,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              "Date range and time slots are only a request and are not guaranteed unless confirmed directly with the sitter.",
              style: TextStyle(color: AppColors.darkGray, fontSize: 14),
            ),
            SizedBox(height: screenHeight * 0.02),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Recurring Appointment",
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Switch(
                  value: _isRecurring,
                  onChanged: (bool value) {
                    setState(() {
                      _isRecurring = value;
                    });
                  },
                  activeColor: AppColors.neutralBeige,
                  activeTrackColor: AppColors.primaryButton,
                  inactiveThumbColor: AppColors.neutralBeige,
                  inactiveTrackColor: AppColors.neutralGray,
                ),
              ],
            ),
            if (_isRecurring)
              Padding(
                padding: EdgeInsets.only(top: screenHeight * 0.01),
                child: Text(
                  "Recurring appointments will repeat weekly on the selected days.",
                  style: TextStyle(color: AppColors.darkGray, fontSize: 14),
                ),
              ),
            const Spacer(),
            CustomButton(
              text: 'CONTINUE',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => AppointmentSummary()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
