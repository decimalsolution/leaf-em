import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';
import 'package:leaf_em/app-colors.dart';

class Wallet extends StatefulWidget {
  @override
  _WalletState createState() => _WalletState();
}

class _WalletState extends State<Wallet> {
  TextEditingController dateController = TextEditingController();
  final List<Map<String, dynamic>> earnings = [
    // {'appointmentNo': 72, 'date': '07-21-2024', 'amount': 8.80},
    // {'appointmentNo': 62, 'date': '06-14-2024', 'amount': 8.00},
    // {'appointmentNo': 55, 'date': '06-09-2024', 'amount': 5.00},
    // {'appointmentNo': 44, 'date': '05-29-2024', 'amount': 0.50},
    // {'appointmentNo': 33, 'date': '05-16-2024', 'amount': 0.75},
  ];

  Future<void> _selectDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (pickedDate != null) {
      setState(() {
        dateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: -10,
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
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_sharp, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(size.width * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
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
                    color: const Color(0xFF304D0A),
                    width: size.width * 0.003,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(size.width * 0.025),
                  borderSide: BorderSide(
                    color: const Color(0xFF304D0A),
                    width: size.width * 0.003,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(size.width * 0.025),
                  borderSide: BorderSide(
                    color: const Color(0xFF304D0A),
                    width: size.width * 0.003,
                  ),
                ),
                suffixIcon: Icon(
                  Icons.calendar_today_outlined,
                  color: Colors.black,
                ),
              ),
            ),
            SizedBox(height: size.height * 0.02),
            Expanded(
              child:
                  earnings.isNotEmpty
                      ? ListView.builder(
                        itemCount: earnings.length,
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
                                        '${earnings[index]['appointmentNo']} (Appointment)',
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
                                        '\$${earnings[index]['amount'].toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontFamily: 'Outfit-Medium',
                                          color: AppColors.darkGreen,
                                        ),
                                      ),
                                      Text(
                                        earnings[index]['date'],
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
                              "You don't have any \n earnings yet!",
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
