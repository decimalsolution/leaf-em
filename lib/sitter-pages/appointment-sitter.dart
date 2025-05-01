import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/pending-appointments.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/sitter-cofirmed.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/sitter-inprogress.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/sitter-past.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/sitter-requested.dart';
import 'package:leaf_em/widgets/button-cards.dart';

class AppointmentSitter extends StatefulWidget {
  const AppointmentSitter({super.key});

  @override
  State<AppointmentSitter> createState() => _AppointmentSitterState();
}

class _AppointmentSitterState extends State<AppointmentSitter> {
  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actionsPadding: EdgeInsets.only(right: screenWidth * 0.01),
        backgroundColor: AppColors.darkGreen,
        title: const Text(
          'My Appointments',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PendingAppointments(),
                    ),
                  );
                },
                child: ButtonCards(
                  title: 'Pending Appointment',
                  imagePath: 'assets/icons/calendar-date-schedule.svg',
                  backgroundColor: Color(0xFF4A6A7C),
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
                        return SitterInProgress();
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
                        return SitterRequestedAppointment();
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
                        return SitterConfirmedAppointment();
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
                        return SitterPastAppointments();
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
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:leaf_em/app-colors.dart';
// class AppointmentSitter extends StatefulWidget {
//   const AppointmentSitter({super.key});

//   @override
//   _AppointmentSitterState createState() => _AppointmentSitterState();
// }

// class _AppointmentSitterState extends State<AppointmentSitter>
//     with TickerProviderStateMixin {
//   late TabController _mainTabController;
//   late TabController _pastTabController;

//   @override
//   void initState() {
//     super.initState();
//     _mainTabController = TabController(length: 4, vsync: this);
//     _pastTabController = TabController(length: 5, vsync: this);

//     _mainTabController.addListener(() {
//       if (!_mainTabController.indexIsChanging &&
//           _mainTabController.index == 3) {
//         setState(() {});
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _mainTabController.dispose();
//     _pastTabController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final double screenWidth = MediaQuery.of(context).size.width;
//     return Scaffold(
//       appBar: AppBar(
//         automaticallyImplyLeading: false,
//         backgroundColor: Colors.green[900],
//         titleSpacing: screenWidth * 0.02,
//         title: const Text(
//           'My Appointments',
//           style: TextStyle(
//             color: Colors.white,
//             fontSize: 24,
//             fontFamily: 'Unbounded-Bold',
//           ),
//         ),
//         bottom: TabBar(
//           isScrollable: true,
//           tabAlignment: TabAlignment.start,
//           controller: _mainTabController,
//           indicatorColor: AppColors.yellow,
//           unselectedLabelStyle: const TextStyle(
//             fontSize: 16,
//             fontFamily: 'Outfit-Medium',
//             // fontWeight: FontWeight.w700,
//             color: Colors.white,
//           ),
//           labelStyle: TextStyle(
//             fontSize: 16,
//             color: AppColors.yellow,
//             fontFamily: 'Outfit-Medium',
//           ),
//           tabs: const [
//             Tab(text: 'In Progress'),
//             Tab(text: 'Requested'),
//             Tab(text: 'Confirmed'),
//             Tab(text: 'Past'),
//           ],
//         ),
//       ),
//       body: TabBarView(
//         controller: _mainTabController,
//         children: [
//           _buildAppointmentList(context, 'In Progress'),
//           _buildAppointmentList(context, 'Requested'),
//           _buildAppointmentList(context, 'Confirmed'),
//           _buildPastAppointmentsTab(),
//         ],
//       ),
//     );
//   }

//   Widget _buildPastAppointmentsTab() {
//     return Column(
//       children: [
//         Container(
//           color: Colors.transparent,
//           child: TabBar(
//             controller: _pastTabController,
//             labelColor: AppColors.coral,
//             unselectedLabelColor: Colors.grey[700],
//             indicatorColor: AppColors.coral,
//             indicatorSize: TabBarIndicatorSize.label,
//             labelStyle: TextStyle(
//               fontSize: 16,
//               fontFamily: 'Outfit-Light',
//               color: AppColors.gray,
//             ),
//             isScrollable: true,
//             tabAlignment: TabAlignment.start,
//             tabs: const [
//               Tab(text: 'Completed'),
//               Tab(text: 'Cancelled'),
//               Tab(text: 'Missed'),
//               Tab(text: 'Refunded'),
//               Tab(text: 'Rejected'),
//             ],
//           ),
//         ),

//         Expanded(
//           child: TabBarView(
//             controller: _pastTabController,
//             children: [
//               _buildPastAppointmentsList(context, 'Completed'),
//               _buildPastAppointmentsList(context, 'Cancelled'),
//               _buildPastAppointmentsList(context, 'Missed'),
//               _buildPastAppointmentsList(context, 'Refunded'),
//               _buildPastAppointmentsList(context, 'Rejected'),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }

// Widget _buildAppointmentList(BuildContext context, String status) {
//   final screenWidth = MediaQuery.of(context).size.width;
//   final screenHeight = MediaQuery.of(context).size.height;
//   return Center(
//     child: Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Image.asset(
//           'assets/images/plant.png',
//           width: screenWidth * 0.9,
//           height: screenHeight * 0.2,
//         ),
//         Text(
//           // "You don't have any $status \n appointments yet!",
//           "You don't have any \n appointments yet!",
//           textAlign: TextAlign.center,
//           style: TextStyle(
//             fontSize: 20,
//             fontFamily: 'Unbounded-Bold',
//             color: AppColors.mediumGreen,
//           ),
//         ),
//         SizedBox(height: screenHeight * 0.02),
//         // Padding(
//         //   padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
//         //   child: CustomButton(
//         //     text: 'FIND A SITTER',
//         //     onPressed: () {
//         //       Navigator.push(
//         //         context,
//         //         MaterialPageRoute(
//         //           builder: (context) {
//         //             return BookAppointmnet();
//         //           },
//         //         ),
//         //       );
//         //     },
//         //   ),
//         // ),
//       ],
//     ),
//   );
// }

// Widget _buildPastAppointmentsList(BuildContext context, String status) {
//   final screenWidth = MediaQuery.of(context).size.width;
//   final screenHeight = MediaQuery.of(context).size.height;
//   return Center(
//     child: Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Image.asset(
//           'assets/images/plant.png',
//           width: screenWidth * 0.9,
//           height: screenHeight * 0.2,
//         ),
//         Text(
//           "You don't have any \n appointments yet!",
//           textAlign: TextAlign.center,
//           style: TextStyle(
//             fontSize: 20,
//             fontFamily: 'Unbounded-Bold',
//             color: AppColors.mediumGreen,
//           ),
//         ),
//       ],
//     ),
//   );
// }
