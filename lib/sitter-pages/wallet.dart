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

  Future<void> _selectDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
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
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.darkGreen,
        title: Text(
          'View Earnings',
          textAlign: TextAlign.start,
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(size.width * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: dateController,
                    readOnly: true,
                    onTap: _selectDate,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                      fontFamily: 'Outfit-Thin',
                      fontWeight: FontWeight.w900,
                    ),
                    decoration: InputDecoration(
                      hintText: "Search by date",
                      hintStyle: TextStyle(
                        color: AppColors.gray,
                        fontSize: 18,
                        fontFamily: 'Outfit-Light',
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(size.width * 0.025),
                        borderSide: BorderSide(
                          color: AppColors.darkGreen,
                          width: size.width * 0.003,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(size.width * 0.025),
                        borderSide: BorderSide(
                          color: AppColors.darkGreen,
                          width: size.width * 0.003,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(size.width * 0.025),
                        borderSide: BorderSide(
                          color: AppColors.darkGreen,
                          width: size.width * 0.003,
                        ),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          dateController.text.isEmpty
                              ? Icons.calendar_today_outlined
                              : Icons.close,
                          color: Colors.black,
                        ),
                        onPressed:
                            dateController.text.isEmpty
                                ? _selectDate
                                : _clearDateFilter,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: size.height * 0.02),
            Expanded(
              child:
                  filteredEarnings.isNotEmpty
                      ? ListView.builder(
                        itemCount: filteredEarnings.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: size.height * 0.01,
                            ),
                            child: Container(
                              padding: EdgeInsets.all(size.width * 0.035),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColors.gray,
                                  width: size.width * 0.002,
                                ),
                                borderRadius: BorderRadius.circular(
                                  size.width * 0.02,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Appt. No.',
                                        style: TextStyle(
                                          fontSize: 18,
                                          color: AppColors.neutralGray,
                                          fontFamily: 'Outfit',
                                        ),
                                      ),
                                      Text(
                                        '${filteredEarnings[index]['appointmentNo']} (Appointment)',
                                        style: TextStyle(
                                          fontFamily: 'Outfit-Medium',
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '\$${filteredEarnings[index]['amount'].toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontFamily: 'Outfit-Medium',
                                          color: AppColors.darkGreen,
                                        ),
                                      ),
                                      Text(
                                        filteredEarnings[index]['date'],
                                        style: TextStyle(
                                          color: AppColors.neutralGray,
                                          fontSize: 14,
                                          fontFamily: 'Outfit-Medium',
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      )
                      : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/plants.png',
                              height: size.height * 0.3,
                              width: size.width * 0.8,
                            ),
                            SizedBox(height: size.height * 0.01),
                            Text(
                              "No earnings found for the selected date!",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 20,
                                fontFamily: 'Unbounded-Bold',
                                color: AppColors.mediumGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
