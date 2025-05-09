import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class CompletedAppointmentOverview extends StatefulWidget {
  const CompletedAppointmentOverview({super.key});

  @override
  State<CompletedAppointmentOverview> createState() =>
      _CompletedAppointmentOverviewState();
}

class _CompletedAppointmentOverviewState
    extends State<CompletedAppointmentOverview> {
  final String _appointmentDate = "May 9, 2025";
  final String _appointmentTime = "10:00 AM - 11:30 AM";
  final String _currentAddress = "123 Green Street, Plant City, FL";
  final double _baseRate = 15.00;
  final double _serviceFee = 1.50;
  final double _total = 16.50;
  final String _serviceDescription = "1-5 Plants";
  final LatLng _currentLatLng = const LatLng(27.964157, -82.452606);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: -screenWidth * 0.02,
        title: const Text(
          'Completed Appointment',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Unbounded-Medium',
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.green[900],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Container(
            //   padding: EdgeInsets.all(screenWidth * 0.03),
            //   width: double.infinity,
            //   decoration: BoxDecoration(
            //     color: Colors.green[100],
            //     borderRadius: BorderRadius.circular(screenWidth * 0.03),
            //     boxShadow: [
            //       BoxShadow(
            //         color: Colors.grey.withOpacity(0.2),
            //         spreadRadius: 2,
            //         blurRadius: 5,
            //         offset: const Offset(0, 3),
            //       ),
            //     ],
            //   ),
            //   child: Row(
            //     children: [
            //       Icon(
            //         Icons.check_circle,
            //         color: Colors.green[700],
            //         size: screenWidth * 0.06,
            //       ),
            //       SizedBox(width: screenWidth * 0.02),
            //       Expanded(
            //         child: Text(
            //           "Appointment Completed",
            //           style: TextStyle(
            //             fontSize: 16,
            //             fontWeight: FontWeight.bold,
            //             color: Colors.green[700],
            //             fontFamily: 'Unbounded-Medium',
            //           ),
            //         ),
            //       ),
            //       Container(
            //         padding: EdgeInsets.symmetric(
            //           horizontal: screenWidth * 0.03,
            //           vertical: screenHeight * 0.005,
            //         ),
            //         decoration: BoxDecoration(
            //           color: Colors.green[700],
            //           borderRadius: BorderRadius.circular(screenWidth * 0.02),
            //         ),
            //         child: Text(
            //           "PAID",
            //           style: TextStyle(
            //             color: Colors.white,
            //             fontWeight: FontWeight.bold,
            //             fontSize: 12,
            //             fontFamily: 'Outfit-Medium',
            //           ),
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
            // SizedBox(height: screenHeight * 0.02),
            Row(
              children: [
                Icon(Icons.location_on, color: AppColors.mediumGreen),
                SizedBox(width: screenWidth * 0.02),
                Text(
                  'Appointment Address',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.mediumGreen,
                    fontFamily: 'Unbounded-Medium',
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.02),
            Container(
              padding: EdgeInsets.all(screenWidth * 0.03),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: screenHeight * 0.2,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      child: GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: _currentLatLng,
                          zoom: 15,
                        ),
                        markers: {
                          Marker(
                            markerId: const MarkerId('currentLocation'),
                            position: _currentLatLng,
                          ),
                        },
                        zoomControlsEnabled: false,
                        myLocationButtonEnabled: false,
                        liteModeEnabled: true,
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    _currentAddress,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                      fontFamily: 'Outfit',
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Row(
              children: [
                Icon(
                  Icons.calendar_month_outlined,
                  color: AppColors.mediumGreen,
                ),
                SizedBox(width: screenWidth * 0.02),
                Text(
                  'Appointment Summary',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.mediumGreen,
                    fontFamily: 'Unbounded-Medium',
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.02),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(screenWidth * 0.03),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Date',
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 16,
                            fontFamily: 'Outfit',
                          ),
                        ),
                        Text(
                          _appointmentDate,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(color: Colors.grey[300]),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Time',
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 16,
                            fontFamily: 'Outfit',
                          ),
                        ),
                        Text(
                          _appointmentTime,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(color: Colors.grey[300]),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.green,
                        size: screenWidth * 0.03,
                      ),
                      SizedBox(width: screenWidth * 0.015),
                      Text(
                        _serviceDescription,
                        style: TextStyle(fontSize: 16, fontFamily: 'Outfit'),
                      ),
                      const Spacer(),
                      Text(
                        '\$${_baseRate.toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 16, fontFamily: 'Outfit'),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Divider(color: Colors.grey[300], thickness: 1),
                  SizedBox(height: screenHeight * 0.01),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Subtotal',
                        style: TextStyle(fontSize: 16, fontFamily: 'Outfit'),
                      ),
                      Text(
                        '\$${_baseRate.toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 16, fontFamily: 'Outfit'),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.005),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Platform Service Fee',
                        style: TextStyle(fontSize: 16, fontFamily: 'Outfit'),
                      ),
                      Text(
                        '\$${_serviceFee.toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 16, fontFamily: 'Outfit'),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Divider(color: Colors.grey[300], thickness: 1),
                  SizedBox(height: screenHeight * 0.01),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Outfit-Medium',
                        ),
                      ),
                      Text(
                        '\$${_total.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Outfit-Medium',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: Icon(Icons.share, color: AppColors.darkGreen),
                    label: Text(
                      'SHARE',
                      style: TextStyle(
                        color: AppColors.darkGreen,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.darkGreen),
                      padding: EdgeInsets.symmetric(
                        vertical: screenHeight * 0.015,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.03),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.download, color: Colors.white),
                    label: const Text(
                      'DOWNLOAD',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryButton,
                      padding: EdgeInsets.symmetric(
                        vertical: screenHeight * 0.015,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
