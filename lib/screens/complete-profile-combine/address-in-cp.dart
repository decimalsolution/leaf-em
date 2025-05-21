import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:leaf_em/app-colors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:leaf_em/parent-pages/parentprofile.dart';
import 'package:leaf_em/sitter-pages/profile-completion-sitter/sitter-background.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-dropdown.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/widgets/progress-divider.dart';

class AddresstoCompleteProfile extends StatefulWidget {
  final String userType;
  const AddresstoCompleteProfile({super.key, required this.userType});

  @override
  State<AddresstoCompleteProfile> createState() =>
      _AddresstoCompleteProfileState();
}

class _AddresstoCompleteProfileState extends State<AddresstoCompleteProfile> {
  final TextEditingController addressController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController zipCodeController = TextEditingController();
  final TextEditingController apartmentNumberController =
      TextEditingController();
  final TextEditingController entryInstructionsController =
      TextEditingController();
  final TextEditingController addnewaddressController = TextEditingController();
  late int currentStep;
  late int totalSteps;
  GoogleMapController? _mapController;
  LatLng? _currentPosition;
  LatLng? _selectedPosition;
  double _radius = 8046.7;

  Set<Marker> _markers = {
    Marker(
      markerId: MarkerId('selectedLocation'),
      position: LatLng(0, 0),
      infoWindow: InfoWindow(title: 'Selected Location'),
    ),
  };
  double milesToMeters(double miles) => miles * 1609.34;
  double metersToMiles(double meters) => meters / 1609.34;

  @override
  void initState() {
    super.initState();
    if (widget.userType == 'Plant Parent') {
      _getCurrentLocation();
    } else {
      _getCurrentLocation();
    }
  }

  @override
  void dispose() {
    apartmentNumberController.dispose();
    addressController.dispose();
    locationController.dispose();
    stateController.dispose();
    cityController.dispose();
    zipCodeController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  // Function to get the current location and set the initial position
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            'Location services are disabled.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontFamily: 'Outfit-Thin',
            ),
          ),
        ),
      );
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(
              'Location permission denied.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontFamily: 'Outfit-Thin',
              ),
            ),
          ),
        );
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            'Location permission permanently denied.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontFamily: 'Outfit-Thin',
            ),
          ),
        ),
      );
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    setState(() {
      _currentPosition = LatLng(position.latitude, position.longitude);
      _selectedPosition = _currentPosition;
      _radius = milesToMeters(5);
      _updateAddressFromLatLng(_currentPosition!);
      _updateMarker(_currentPosition!);
    });
  }

  // Function to update the marker on the map
  void _updateMarker(LatLng position) {
    setState(() {
      _markers = {
        Marker(
          markerId: MarkerId('addnewaddressController'),
          position: position,
          infoWindow: InfoWindow(title: '${addnewaddressController.text}'),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
        ),
      };
    });
  }

  // Function to update the address from latitude and longitude
  Future<void> _updateAddressFromLatLng(LatLng position) async {
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${position.latitude}&lon=${position.longitude}&zoom=18',
      );
      final response = await http.get(
        url,
        headers: {'User-Agent': 'YourAppName/1.0 (your.email@example.com)'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final address = data['display_name'] ?? 'Unknown address';
        setState(() {
          addnewaddressController.text = address;
        });
      } else {
        throw Exception('Failed to reverse geocode');
      }
    } catch (e) {
      print('Error reverse geocoding: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            'Error fetching address. Please try again.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontFamily: 'Outfit-Thin',
            ),
          ),
        ),
      );
    }
  }

  // Function to search for an address using Nominatim API
  Future<void> _searchAddress(String query) async {
    if (query.isEmpty) return;

    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search?format=jsonv2&q=${Uri.encodeQueryComponent(query)}&addressdetails=1&limit=1',
      );
      final response = await http.get(
        url,
        headers: {'User-Agent': 'YourAppName/1.0 (your.email@example.com)'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          final result = data[0];
          final newPosition = LatLng(
            double.parse(result['lat']),
            double.parse(result['lon']),
          );

          setState(() {
            _selectedPosition = newPosition;
            addnewaddressController.text = result['display_name'] ?? query;
            _updateMarker(newPosition);
          });

          _mapController?.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(target: newPosition, zoom: 12),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              content: Text(
                'No results found for "$query".',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontFamily: 'Outfit-Thin',
                ),
              ),
            ),
          );
        }
      } else {
        throw Exception('Failed to search address');
      }
    } catch (e) {
      print('Error searching address: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            'Error searching address. Please try again.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontFamily: 'Outfit-Thin',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.05,
                  vertical: screenHeight * 0.02,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Spacer(),
                        Text(
                          widget.userType == 'Plant Parent'
                              ? 'Add Parent Address'
                              : 'Add Sitter Address',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.lightGreen,
                            fontFamily: 'Unbounded-Medium',
                          ),
                        ),
                        Spacer(),
                        IconButton(
                          icon: SvgPicture.asset(
                            'assets/icons/user-rounded.svg',
                            color: AppColors.lightGreen,
                            width: screenWidth * 0.06,
                          ),
                          onPressed: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder:
                                    (context) => Parentprofile(
                                      userType: '',
                                      isLimitedView: true,
                                    ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    ProgressDivider(
                      userType: widget.userType,
                      currentStep: widget.userType == 'Plant Parent' ? 2 : 2,
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Center(
                      child: Text(
                        widget.userType == 'Plant Parent'
                            ? 'Add Parent Address'
                            : 'Add Sitter Address',
                        style: TextStyle(
                          fontSize: 20,
                          color: AppColors.mediumGreen,
                          fontFamily: 'Unbounded-Medium',
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '* ',
                              style: TextStyle(
                                color: AppColors.coral,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Indicates a required field',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                                fontFamily: 'Outfit-Regular',
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: screenHeight * 0.015),
                        // CustomTextInput(
                        //   placeholder: 'Enter Address*',
                        //   maxLines: 1,
                        //   keyboardType: TextInputType.text,
                        //   validator: Validators.validateAddress,
                        //   controller: addressController,
                        // ),
                        // SizedBox(height: screenHeight * 0.015),
                        CustomTextInput(
                          placeholder: 'Enter Location (Home/Office)*',
                          maxLines: 1,
                          keyboardType: TextInputType.text,
                        ),
                        SizedBox(height: screenHeight * 0.015),
                        CustomSearchableDropdown(
                          hintText: 'Select States *',
                          items: [
                            'Alabama',
                            'Alaska',
                            'Arizona',
                            'Arkansas',
                            'California',
                            'Colorado',
                            'Connecticut',
                            'Delaware',
                            'Florida',
                            'Georgia',
                            'Hawaii',
                            'Idaho',
                            'Illinois',
                            'Indiana',
                            'Iowa',
                            'Kansas',
                            'Kentucky',
                            'Louisiana',
                            'Maine',
                            'Maryland',
                            'Massachusetts',
                            'Michigan',
                            'Minnesota',
                            'Mississippi',
                            'Missouri',
                            'Montana',
                            'Nebraska',
                            'Nevada',
                            'New Hampshire',
                            'New Jersey',
                            'New Mexico',
                            'New York',
                            'North Carolina',
                            'North Dakota',
                            'Ohio',
                            'Oklahoma',
                            'Oregon',
                            'Pennsylvania',
                            'Rhode Island',
                            'South Carolina',
                            'South Dakota',
                            'Tennessee',
                            'Texas',
                            'Utah',
                            'Vermont',
                            'Virginia',
                            'Washington',
                            'West Virginia',
                            'Wisconsin',
                            'Wyoming',
                          ],
                          selectedItems: [],
                        ),
                        SizedBox(height: screenHeight * 0.015),
                        CustomTextInput(
                          placeholder: 'Enter City*',
                          maxLines: 1,
                          keyboardType: TextInputType.text,
                        ),
                        SizedBox(height: screenHeight * 0.015),
                        CustomTextInput(
                          placeholder: 'Enter Zip Code*',
                          maxLines: 1,
                          keyboardType: TextInputType.number,
                        ),
                        SizedBox(height: screenHeight * 0.015),
                        CustomTextInput(
                          placeholder: 'Enter Street 1*',
                          maxLines: 1,
                          keyboardType: TextInputType.text,
                        ),
                        SizedBox(height: screenHeight * 0.015),
                        CustomTextInput(
                          placeholder: 'Enter Street 2',
                          maxLines: 1,
                          keyboardType: TextInputType.text,
                        ),
                        if (widget.userType == 'Plant Parent') ...[
                          SizedBox(height: screenHeight * 0.015),
                          CustomTextInput(
                            placeholder: 'Apartment Number*',
                            maxLines: 1,
                            controller: apartmentNumberController,
                            keyboardType: TextInputType.number,
                          ),
                          SizedBox(height: screenHeight * 0.015),
                          Text(
                            'Entry Instructions',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 16,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.015),
                          TextField(
                            controller: entryInstructionsController,
                            maxLines: 3,
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 20,
                              fontFamily: 'Outfit-Thin',
                              fontWeight: FontWeight.w900,
                            ),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              hintText:
                                  'Let your sitter know how to get into your home/office...',
                              hintStyle: TextStyle(
                                color: Color(0xff6C6963),
                                fontSize: 16,
                                fontFamily: 'Outfit-Thin',
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.035,
                                ),
                                borderSide: BorderSide(
                                  color: AppColors.darkGreen,
                                  width: screenWidth * 0.003,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.035,
                                ),
                                borderSide: BorderSide(
                                  color: AppColors.darkGreen,
                                  width: screenWidth * 0.003,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.035,
                                ),
                                borderSide: BorderSide(
                                  color: AppColors.darkGreen,
                                  width: screenWidth * 0.003,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.015),
                          SizedBox(
                            height: screenHeight * 0.3,
                            child:
                                _selectedPosition == null
                                    ? Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.primaryButton,
                                      ),
                                    )
                                    : GoogleMap(
                                      scrollGesturesEnabled: false,
                                      initialCameraPosition: CameraPosition(
                                        target: _selectedPosition!,
                                        zoom: 14,
                                      ),
                                      markers: _markers,
                                      onMapCreated: (
                                        GoogleMapController controller,
                                      ) {
                                        _mapController = controller;
                                      },
                                      myLocationEnabled: true,
                                      myLocationButtonEnabled: true,
                                    ),
                          ),
                        ],
                        if (widget.userType != 'Plant Parent') ...[
                          SizedBox(height: screenHeight * 0.015),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                "Radius: ${metersToMiles(_radius).toStringAsFixed(0)} miles",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontFamily: 'Outfit-Regular',
                                  color: Colors.black,
                                ),
                              ),
                              SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  trackHeight: 4.0,
                                  thumbShape: RoundSliderThumbShape(
                                    enabledThumbRadius: 8.0,
                                  ),
                                  overlayShape: RoundSliderOverlayShape(
                                    overlayRadius: 16.0,
                                  ),
                                  tickMarkShape: RoundSliderTickMarkShape(
                                    tickMarkRadius: 2.0,
                                  ),
                                  showValueIndicator: ShowValueIndicator.always,
                                ),
                                child: Slider(
                                  value: metersToMiles(_radius),
                                  min: 0,
                                  max: 50,
                                  divisions: 50,
                                  activeColor: AppColors.primaryButton,
                                  label:
                                      "${metersToMiles(_radius).toStringAsFixed(0)} miles",
                                  onChanged: (newMiles) {
                                    setState(() {
                                      _radius = milesToMeters(newMiles);
                                    });
                                  },
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16.0,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _buildTickLabel("0"),
                                    _buildTickLabel("10"),
                                    _buildTickLabel("20"),
                                    _buildTickLabel("30"),
                                    _buildTickLabel("40"),
                                    _buildTickLabel("50"),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.02),
                          TextField(
                            controller: addnewaddressController,
                            keyboardType: TextInputType.streetAddress,
                            maxLines: 1,
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 16,
                              fontFamily: 'Outfit-Thin',
                              fontWeight: FontWeight.w900,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search service area address',
                              hintStyle: TextStyle(
                                color: AppColors.gray,
                                fontSize: 16,
                                fontFamily: 'Outfit-Thin',
                                fontWeight: FontWeight.w900,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.035,
                                ),
                                borderSide: BorderSide(
                                  color: AppColors.darkGreen,
                                  width: screenWidth * 0.003,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.035,
                                ),
                                borderSide: BorderSide(
                                  color: AppColors.darkGreen,
                                  width: screenWidth * 0.003,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.035,
                                ),
                                borderSide: BorderSide(
                                  color: AppColors.darkGreen,
                                  width: screenWidth * 0.003,
                                ),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.035,
                                ),
                                borderSide: BorderSide(
                                  color: Colors.red,
                                  width: screenWidth * 0.003,
                                ),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.04,
                                vertical: screenHeight * 0.015,
                              ),
                              suffixIcon: Icon(Icons.search),
                            ),
                            onSubmitted: (value) {
                              _searchAddress(value);
                            },
                          ),
                          SizedBox(height: screenHeight * 0.015),
                          SizedBox(
                            height: screenHeight * 0.3,
                            child:
                                _selectedPosition == null
                                    ? Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.primaryButton,
                                      ),
                                    )
                                    : GoogleMap(
                                      initialCameraPosition: CameraPosition(
                                        target: _selectedPosition!,
                                        zoom: 14,
                                      ),
                                      circles: {
                                        Circle(
                                          circleId: CircleId('serviceArea'),
                                          center: _selectedPosition!,
                                          radius: _radius,
                                          fillColor: Colors.green.withOpacity(
                                            0.3,
                                          ),
                                          strokeWidth: 2,
                                          strokeColor: Colors.green,
                                        ),
                                      },
                                      markers: _markers,
                                      onMapCreated: (
                                        GoogleMapController controller,
                                      ) {
                                        _mapController = controller;
                                      },
                                      onTap: (LatLng position) {
                                        setState(() {
                                          _selectedPosition = position;
                                          _updateAddressFromLatLng(position);
                                          _updateMarker(position);
                                        });
                                      },
                                      myLocationEnabled: true,
                                      myLocationButtonEnabled: true,
                                    ),
                          ),
                        ],
                        SizedBox(height: screenHeight * 0.03),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                left: screenWidth * 0.03,
                right: screenWidth * 0.03,
                bottom:
                    MediaQuery.of(context).viewInsets.bottom > 0
                        ? screenHeight * 0.02
                        : screenHeight * 0.02,
              ),
              child: CustomButton(
                text: 'NEXT',
                onPressed: () {
                  if (widget.userType == 'Plant Parent') {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        final double screenWidth =
                            MediaQuery.of(context).size.width;
                        final double screenHeight =
                            MediaQuery.of(context).size.height;
                        return AlertDialog(
                          contentPadding: EdgeInsets.all(screenWidth * 0.05),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.03,
                            ),
                          ),
                          backgroundColor: Colors.white,
                          content: SizedBox(
                            width: screenWidth * 0.8,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: screenWidth * 0.135,
                                ),
                                SizedBox(height: screenHeight * 0.01),
                                Text(
                                  "Success",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 20,
                                    fontFamily: 'Unbounded-Medium',
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.01),
                                Text(
                                  "You've Completed Your Profile Successfully!",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 16,
                                    fontFamily: 'Outfit-Regular',
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.02),
                                SizedBox(
                                  width: screenWidth * 0.3,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder:
                                              (context) => MainScreen(
                                                userType: widget.userType,
                                                initialIndex: 0,
                                              ),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryButton,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          8.0,
                                        ),
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: screenWidth * 0.1,
                                        vertical: screenHeight * 0.015,
                                      ),
                                    ),
                                    child: Text(
                                      'OK',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontFamily: 'Outfit-Regular',
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) =>
                                SitterBackground(userType: widget.userType),
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTickLabel(String value) {
    return Text(
      "$value mi",
      style: TextStyle(fontSize: 12, color: Colors.grey),
    );
  }
}
