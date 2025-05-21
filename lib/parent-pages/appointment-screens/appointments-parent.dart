import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/confirmed-appointments.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/in-progess.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/requested-appointmnets.dart';
import 'package:leaf_em/parent-pages/appointment-screens/book-appointment.dart';
import 'package:leaf_em/widgets/button-cards.dart';

class AppointmentsParent extends StatefulWidget {
  const AppointmentsParent({super.key});

  @override
  State<AppointmentsParent> createState() => _AppointmentsParentState();
}

class _AppointmentsParentState extends State<AppointmentsParent> {
  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actionsPadding: EdgeInsets.only(right: screenWidth * 0.01),
        backgroundColor: AppColors.darkGreen,
        titleSpacing: screenWidth * 0.02,
        title: const Text(
          'My Appointments',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: screenWidth * 0.01),
            child: FloatingActionButton(
              mini: true,
              heroTag: 'add-appointment',
              backgroundColor: AppColors.coral,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return BookAppointmnet();
                    },
                  ),
                );
              },
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => BookAppointmnet()),
                );
              },
              child: ButtonCards(
                title: 'Book an Appointment',
                imagePath: 'assets/icons/calendar-date-schedule.svg',
                backgroundColor: AppColors.primaryButton,
              ),
            ),
            SizedBox(height: screenHeight * 0.015),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return InProgress();
                    },
                  ),
                );
              },
              child: ButtonCards(
                title: 'In Progress Appointment',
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
                      return RequestedAppointment();
                    },
                  ),
                );
              },
              child: ButtonCards(
                title: 'Requested Appointment',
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
                      return ConfirmedAppointments();
                    },
                  ),
                );
              },
              child: ButtonCards(
                title: 'Confrimed Appointment',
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
                      return PastAppointments();
                    },
                  ),
                );
              },
              child: ButtonCards(
                title: 'Past Appointment',
                imagePath: 'assets/icons/calendar-date-schedule.svg',
                backgroundColor: AppColors.yellow,
                showNumber: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
