import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/in-progess.dart';
import 'package:leaf_em/parent-pages/appoinments-cards/past-appt/cancelled-appointment.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bookappointment.dart';
import 'package:leaf_em/parent-pages/payment/view-payments.dart';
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
        Padding(
          padding: EdgeInsets.all(size.width * 0.04),
          child: Column(
            children: [
              InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => Bookappointment()),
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
                  Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (context) => InProgress()));
                },
                child: ButtonCards(
                  title: 'In Progress Appointments',
                  imagePath: 'assets/icons/calendar-date-schedule.svg',
                  showNumber: true,
                  backgroundColor: AppColors.teal,
                ),
              ),
              SizedBox(height: size.height * 0.02),
              InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => CancelledAppointment(),
                    ),
                  );
                },
                child: ButtonCards(
                  title: 'Cancelled Appointments',
                  imagePath: 'assets/icons/calendar-date-schedule.svg',
                  showNumber: true,
                  backgroundColor: AppColors.lightGreen,
                ),
              ),
              SizedBox(height: size.height * 0.02),
              InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => ViewPayments()),
                  );
                },
                child: ButtonCards(
                  title: 'Payments',
                  imagePath: 'assets/icons/payment-confirmation.svg',
                  showNumber: true,
                  backgroundColor: AppColors.sage,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
