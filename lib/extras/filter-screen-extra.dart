// SizedBox(height: screenHeight * 0.01),
                  // Text(
                  //   'Filter Sitters By Services',
                  //   style: TextStyle(
                  //     color: Colors.white,
                  //     fontSize: 16,
                  //     fontFamily: 'Outfit-Medium',
                  //   ),
                  // ),
                  // SingleChildScrollView(
                  //   scrollDirection: Axis.horizontal,
                  //   padding: EdgeInsets.symmetric(
                  //     vertical: screenHeight * 0.015,
                  //   ),
                  //   child: Row(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     children: [
                  //       Column(
                  //         crossAxisAlignment: CrossAxisAlignment.start,
                  //         children: [
                  //           Text(
                  //             'Filters',
                  //             style: TextStyle(
                  //               fontSize: 14,
                  //               fontFamily: 'Outfit-Light',
                  //               color: Colors.white,
                  //             ),
                  //           ),
                  //           SizedBox(height: screenHeight * 0.01),
                  //           Container(
                  //             height: screenHeight * 0.04,
                  //             alignment: Alignment.centerLeft,
                  //             child: GestureDetector(
                  //               onTap: () {
                  //                 showModalBottomSheet(
                  //                   context: context,
                  //                   isScrollControlled: true,
                  //                   backgroundColor: Colors.transparent,
                  //                   builder: (context) => FilterScreen(),
                  //                 ).then((result) {
                  //                   if (result != null) {
                  //                     setState(() {
                  //                       showMapView = true;
                  //                       selectedServices =
                  //                           result as List<String>;
                  //                     });
                  //                   }
                  //                 });
                  //               },
                  //               child: Stack(
                  //                 children: [
                  //                   Icon(
                  //                     Icons.tune,
                  //                     color: Colors.white,
                  //                     size: screenWidth * 0.07,
                  //                   ),
                  //                   if (selectedServices.isNotEmpty)
                  //                     Positioned(
                  //                       right: 0,
                  //                       top: 0,
                  //                       child: Container(
                  //                         padding: EdgeInsets.all(2),
                  //                         decoration: BoxDecoration(
                  //                           color: AppColors.coral,
                  //                           shape: BoxShape.circle,
                  //                         ),
                  //                         child: Text(
                  //                           selectedServices.length.toString(),
                  //                           style: TextStyle(
                  //                             color: Colors.white,
                  //                             fontSize: 12,
                  //                           ),
                  //                         ),
                  //                       ),
                  //                     ),
                  //                 ],
                  //               ),
                  //             ),
                  //           ),
                  //         ],
                  //       ),
                  //       SizedBox(width: screenWidth * 0.03),
                  //       Column(
                  //         crossAxisAlignment: CrossAxisAlignment.start,
                  //         children: [
                  //           Text(
                  //             "Location",
                  //             style: TextStyle(
                  //               fontSize: 14,
                  //               fontFamily: 'Outfit-Light',
                  //               color: Colors.white,
                  //             ),
                  //           ),
                  //           SizedBox(height: screenHeight * 0.01),
                  //           SizedBox(
                  //             width: screenWidth * 0.3,
                  //             child: DropdownButtonFormField<String>(
                  //               icon: const Icon(
                  //                 Icons.keyboard_arrow_down_sharp,
                  //                 color: Colors.white,
                  //               ),
                  //               iconSize: screenWidth * 0.06,
                  //               menuMaxHeight: screenHeight * 0.2,
                  //               isExpanded: true,
                  //               dropdownColor: Colors.white,
                  //               decoration: InputDecoration(
                  //                 filled: true,
                  //                 fillColor: Colors.white,
                  //                 disabledBorder: OutlineInputBorder(
                  //                   borderSide: BorderSide(
                  //                     color: AppColors.darkGreen,
                  //                   ),
                  //                   borderRadius: BorderRadius.circular(
                  //                     screenWidth * 0.03,
                  //                   ),
                  //                 ),
                  //                 enabledBorder: OutlineInputBorder(
                  //                   borderSide: BorderSide(
                  //                     color: AppColors.darkGreen,
                  //                   ),
                  //                   borderRadius: BorderRadius.circular(
                  //                     screenWidth * 0.03,
                  //                   ),
                  //                 ),
                  //                 focusedBorder: OutlineInputBorder(
                  //                   borderSide: BorderSide(
                  //                     color: AppColors.darkGreen,
                  //                   ),
                  //                   borderRadius: BorderRadius.circular(
                  //                     screenWidth * 0.03,
                  //                   ),
                  //                 ),
                  //                 border: OutlineInputBorder(
                  //                   borderSide: BorderSide(
                  //                     color: AppColors.darkGreen,
                  //                   ),
                  //                   borderRadius: BorderRadius.circular(
                  //                     screenWidth * 0.03,
                  //                   ),
                  //                 ),
                  //                 contentPadding: EdgeInsets.symmetric(
                  //                   horizontal: screenWidth * 0.03,
                  //                   vertical: screenHeight * 0.01,
                  //                 ),
                  //               ),
                  //               hint: Text(
                  //                 selectedLocation,
                  //                 style: TextStyle(
                  //                   fontSize: 18,
                  //                   fontFamily: 'Outfit-Light',
                  //                   fontWeight: FontWeight.w500,
                  //                   color: AppColors.gray,
                  //                 ),
                  //               ),
                  //               items: [
                  //                 DropdownMenuItem(
                  //                   value: "Location 1",
                  //                   child: Text(
                  //                     "Location 1",
                  //                     style: TextStyle(
                  //                       fontSize: 16,
                  //                       fontFamily: 'Outfit-Light',
                  //                       fontWeight: FontWeight.w500,
                  //                       color: Colors.black,
                  //                     ),
                  //                   ),
                  //                 ),
                  //                 DropdownMenuItem(
                  //                   value: "Location 2",
                  //                   child: Text(
                  //                     "Location 2",
                  //                     style: TextStyle(
                  //                       fontSize: 16,
                  //                       fontFamily: 'Outfit-Light',
                  //                       fontWeight: FontWeight.w500,
                  //                       color: Colors.black,
                  //                     ),
                  //                   ),
                  //                 ),
                  //                 DropdownMenuItem(
                  //                   value: "Location 3",
                  //                   child: Text(
                  //                     "Location 3",
                  //                     style: TextStyle(
                  //                       fontSize: 16,
                  //                       fontFamily: 'Outfit-Light',
                  //                       fontWeight: FontWeight.w500,
                  //                       color: Colors.black,
                  //                     ),
                  //                   ),
                  //                 ),
                  //               ],
                  //               onChanged: (value) {
                  //                 setState(() {
                  //                   selectedLocation = value ?? "Location";
                  //                 });
                  //               },
                  //             ),
                  //           ),
                  //         ],
                  //       ),
                  //       SizedBox(width: screenWidth * 0.02),
                  //       Column(
                  //         crossAxisAlignment: CrossAxisAlignment.start,
                  //         children: [
                  //           Text(
                  //             "Select services",
                  //             style: TextStyle(
                  //               fontSize: 14,
                  //               fontFamily: 'Outfit-Light',
                  //               color: Colors.white,
                  //             ),
                  //           ),
                  //           SizedBox(height: screenHeight * 0.01),
                  //           SizedBox(
                  //             width: screenWidth * 0.4,
                  //             child: TextField(
                  //               readOnly: true,
                  //               onTap: () {
                  //                 showDialog(
                  //                   context: context,
                  //                   builder:
                  //                       (context) => FilterDialog(
                  //                         availableServices: availableServices,
                  //                         selectedServices: selectedServices,
                  //                         onSave: (updatedServices) {
                  //                           setState(() {
                  //                             selectedServices =
                  //                                 updatedServices;
                  //                           });
                  //                         },
                  //                       ),
                  //                 );
                  //               },
                  //               controller: TextEditingController(
                  //                 text:
                  //                     selectedServices.isEmpty
                  //                         ? "Select your services"
                  //                         : selectedServices.join(", "),
                  //               ),
                  //               decoration: InputDecoration(
                  //                 filled: true,
                  //                 fillColor: Colors.white,
                  //                 suffixIcon: Icon(
                  //                   Icons.keyboard_arrow_down_sharp,
                  //                   size: screenWidth * 0.05,
                  //                   color: Colors.black,
                  //                 ),
                  //                 contentPadding: EdgeInsets.symmetric(
                  //                   horizontal: screenWidth * 0.03,
                  //                   vertical: screenHeight * 0.013,
                  //                 ),
                  //                 disabledBorder: OutlineInputBorder(
                  //                   borderSide: BorderSide(
                  //                     color: Colors.green.shade900,
                  //                   ),
                  //                   borderRadius: BorderRadius.circular(
                  //                     screenWidth * 0.03,
                  //                   ),
                  //                 ),
                  //                 enabledBorder: OutlineInputBorder(
                  //                   borderSide: BorderSide(
                  //                     color: Colors.green.shade900,
                  //                   ),
                  //                   borderRadius: BorderRadius.circular(
                  //                     screenWidth * 0.03,
                  //                   ),
                  //                 ),
                  //                 focusedBorder: OutlineInputBorder(
                  //                   borderSide: BorderSide(
                  //                     color: Colors.green.shade900,
                  //                   ),
                  //                   borderRadius: BorderRadius.circular(
                  //                     screenWidth * 0.03,
                  //                   ),
                  //                 ),
                  //                 border: OutlineInputBorder(
                  //                   borderRadius: BorderRadius.circular(8),
                  //                   borderSide: const BorderSide(
                  //                     color: Colors.grey,
                  //                   ),
                  //                 ),
                  //               ),
                  //               style: TextStyle(
                  //                 fontSize: 18,
                  //                 fontFamily: 'Outfit-Light',
                  //                 fontWeight: FontWeight.w500,
                  //                 color: AppColors.gray,
                  //               ),
                  //             ),
                  //           ),
                  //         ],
                  //       ),
                  //     ],
                  //   ),
                  // ),