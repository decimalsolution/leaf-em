import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/cancelled-appointment.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/completed-appointmnet.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/missed-appointment.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/refunded-appointments.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/rejected-appointmnets.dart';
import 'package:leaf_em/widgets/button-cards.dart';

class PastAppointments extends StatelessWidget {
  const PastAppointments({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          "Past Appointments",
          style: TextStyle(
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.cream,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.cream),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return CompletedAppointmnet();
                    },
                  ),
                );
              },
              child: ButtonCards(
                title: 'Completed Appointment',
                imagePath: 'assets/icons/calendar-date-schedule.svg',
                backgroundColor: AppColors.teal,
                showNumber: true,
              ),
            ),
            SizedBox(height: screenHeight * 0.015),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return CancelledAppointment();
                    },
                  ),
                );
              },
              child: ButtonCards(
                title: 'Cancelled Appointments',
                imagePath: 'assets/icons/calendar-date-schedule.svg',
                backgroundColor: AppColors.lightGreen,
                showNumber: true,
              ),
            ),
            SizedBox(height: screenHeight * 0.015),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return MissedAppointment();
                    },
                  ),
                );
              },
              child: ButtonCards(
                title: 'Missed Appointments',
                imagePath: 'assets/icons/calendar-date-schedule.svg',
                backgroundColor: AppColors.coral,
                showNumber: true,
              ),
            ),
            SizedBox(height: screenHeight * 0.015),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return RefundedAppointments();
                    },
                  ),
                );
              },
              child: ButtonCards(
                title: 'Refeunded Appointments',
                imagePath: 'assets/icons/calendar-date-schedule.svg',
                backgroundColor: AppColors.yellow,
                showNumber: true,
              ),
            ),
            SizedBox(height: screenHeight * 0.015),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return RejectedAppointmnet();
                    },
                  ),
                );
              },
              child: ButtonCards(
                title: 'Rejected Appointments',
                imagePath: 'assets/icons/calendar-date-schedule.svg',
                backgroundColor: AppColors.rememberMeColor,
                showNumber: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
