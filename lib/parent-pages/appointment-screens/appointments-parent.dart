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
        child: SingleChildScrollView(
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
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:leaf_em/app-colors.dart';
// import 'package:leaf_em/parent-pages/appointment-screens/book-appointment.dart';
// import 'package:leaf_em/widgets/custom-button.dart';

// class AppointmentsParent extends StatefulWidget {
//   const AppointmentsParent({super.key});

//   @override
//   _AppointmentsParentState createState() => _AppointmentsParentState();
// }

// class _AppointmentsParentState extends State<AppointmentsParent>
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
//         actions: [
//           Padding(
//             padding: EdgeInsets.only(right: screenWidth * 0.01),
//             child: FloatingActionButton(
//               mini: true,
//               heroTag: 'add-appointment',
//               backgroundColor: AppColors.coral,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) {
//                       return BookAppointmnet();
//                     },
//                   ),
//                 );
//               },
//               child: const Icon(Icons.add, color: Colors.white),
//             ),
//           ),
//         ],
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
        // Image.asset(
        //   'assets/images/plant.png',
        //   width: screenWidth * 0.9,
        //   height: screenHeight * 0.2,
        // ),
        // Text(
        //   // "You don't have any $status \n appointments yet!",
        //   "You don't have any \n appointments yet!",
        //   textAlign: TextAlign.center,
        //   style: TextStyle(
        //     fontSize: 20,
        //     fontFamily: 'Unbounded-Bold',
        //     color: AppColors.mediumGreen,
        //   ),
        // ),
        // SizedBox(height: screenHeight * 0.02),
        // Padding(
        //   padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
        //   child: CustomButton(
        //     text: 'FIND A SITTER',
        //     onPressed: () {
        //       Navigator.push(
        //         context,
        //         MaterialPageRoute(
        //           builder: (context) {
        //             return BookAppointmnet();
        //           },
        //         ),
        //       );
        //     },
        //   ),
        // ),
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
