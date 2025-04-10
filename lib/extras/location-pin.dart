// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:geocoding/geocoding.dart';

// class LocationPin extends StatefulWidget {
//   const LocationPin({super.key});

//   @override
//   State<LocationPin> createState() => _LocationPinState();
// }

// class _LocationPinState extends State<LocationPin> {
//   late GoogleMapController mapController;
//   LatLng _currentPosition = const LatLng(
//     33.6844,
//     73.0479,
//   ); // Default location (Islamabad)
//   String _currentAddress = "Fetching address...";
//   Marker? _marker;

//   @override
//   void initState() {
//     super.initState();
//     _getCurrentLocation();
//   }

//   /// Gets current location and updates the address.
//   Future<void> _getCurrentLocation() async {
//     bool serviceEnabled;
//     LocationPermission permission;

//     serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (!serviceEnabled) return;

//     permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//       if (permission == LocationPermission.deniedForever) return;
//     }

//     Position position = await Geolocator.getCurrentPosition();
//     setState(() {
//       _currentPosition = LatLng(position.latitude, position.longitude);
//       _marker = Marker(
//         markerId: const MarkerId("current-location"),
//         position: _currentPosition,
//         infoWindow: const InfoWindow(title: "Current Location"),
//       );
//     });

//     _getAddressFromLatLng(position.latitude, position.longitude);

//     // ignore: unnecessary_null_comparison
//     if (mapController != null) {
//       mapController.animateCamera(CameraUpdate.newLatLng(_currentPosition));
//     }
//   }

//   /// Converts latitude and longitude to a human-readable address.
//   Future<void> _getAddressFromLatLng(double lat, double lng) async {
//     try {
//       List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
//       Placemark place = placemarks[0];

//       setState(() {
//         _currentAddress =
//             "${place.street}, ${place.locality}, ${place.postalCode}, ${place.country}";
//       });
//     } catch (e) {
//       setState(() {
//         _currentAddress = "Unable to get address";
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.green),
//           onPressed: () {},
//         ),
//         title: const Text(
//           "Add New Address",
//           style: TextStyle(
//             color: Colors.green,
//             fontWeight: FontWeight.bold,
//             fontSize: 18,
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {},
//             child: Text(
//               "Skip",
//               style: TextStyle(
//                 color: Colors.green[700],
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: GoogleMap(
//               initialCameraPosition: CameraPosition(
//                 target: _currentPosition,
//                 zoom: 15,
//               ),
//               onMapCreated: (GoogleMapController controller) {
//                 mapController = controller;
//               },
//               markers: _marker != null ? {_marker!} : {},
//             ),
//           ),
//           Container(
//             padding: const EdgeInsets.all(20),
//             decoration: const BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.only(
//                 topLeft: Radius.circular(20),
//                 topRight: Radius.circular(20),
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black12,
//                   blurRadius: 5,
//                   spreadRadius: 2,
//                 ),
//               ],
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   "Add a New Address",
//                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                 ),
//                 const SizedBox(height: 10),
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: Colors.grey[200],
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(Icons.location_on, color: Colors.green),
//                       const SizedBox(width: 8),
//                       Expanded(
//                         child: Text(
//                           _currentAddress,
//                           style: const TextStyle(fontSize: 14),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     onPressed: () {
//                       // Add address logic
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.redAccent,
//                       padding: const EdgeInsets.symmetric(vertical: 14),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                     ),
//                     child: const Text(
//                       "ADD ADDRESS",
//                       style: TextStyle(color: Colors.white, fontSize: 16),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
