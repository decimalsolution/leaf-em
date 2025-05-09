import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-cancelled.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-completed.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-missed.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-refunded.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-rejected.dart';
import 'package:leaf_em/widgets/button-cards.dart';

class SitterPastAppointments extends StatelessWidget {
  const SitterPastAppointments({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: Text(
          "Past Appointments",
          style: TextStyle(
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.cream,
          ),
        ),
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
                      return SitterCompletedAppointment();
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
                      return SitterCancelled();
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
                      return SitterMissedAppointment();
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
                      return SitterRefundedAppointment();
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
                      return SitterRejectedAppointment();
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
