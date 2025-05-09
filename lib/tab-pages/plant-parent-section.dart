import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/flow-screens/appointment-overview-check-in.dart';
// import 'package:leaf_em/flow-screens/check-out.dart';
// import 'package:leaf_em/parent-pages/appoinments-cards/in-progess.dart';
import 'package:leaf_em/parent-pages/appointment-screens/book-appointment.dart';
import 'package:leaf_em/widgets/button-cards.dart';

class PlantParentSection extends StatefulWidget {
  final Function(int) onTabChange;
  final String userType;

  const PlantParentSection({
    super.key,
    required this.onTabChange,
    required this.userType,
  });

  @override
  _PlantParentSectionState createState() => _PlantParentSectionState();
}

class _PlantParentSectionState extends State<PlantParentSection> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(height: size.height * 0.01),
        Text(
          "Welcome to Leaf'Em!",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            fontFamily: 'Outfit-Medium',
            color: AppColors.darkGreen,
          ),
        ),
        SizedBox(height: size.height * 0.01),
        Text(
          "We are here to help you with your plant care needs.",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontFamily: 'Outfit-Medium',
            color: AppColors.darkGreen,
          ),
        ),
        SizedBox(height: size.height * 0.01),
        Padding(
          padding: EdgeInsets.all(size.width * 0.04),
          child: Column(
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
              SizedBox(height: size.height * 0.02),
              InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => AppointmentOverviewCheckIn(),
                    ),
                  );
                },
                child: ButtonCards(
                  title: 'Current Appointments',
                  imagePath: 'assets/icons/9653427611715236948.svg',
                  showNumber: true,
                  backgroundColor: AppColors.lightGreen,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
