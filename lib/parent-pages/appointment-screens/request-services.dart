import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/models/group-service-location.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/tab-pages/bed-garden.dart';
import 'package:leaf_em/tab-pages/potted-plants.dart';
import 'package:leaf_em/widgets/appointment_header.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:leaf_em/services/service_location_service.dart';

class RequestServices extends StatefulWidget {
  const RequestServices({super.key});

  @override
  State<RequestServices> createState() => _RequestServicesState();
}

class _RequestServicesState extends State<RequestServices> {
  bool isPotted = true;

  final ServiceLocationService _serviceLocationService =
      ServiceLocationService();
  List<dynamic> sitterServices = [];
  List<dynamic> sitterServicesPotted = [];
  List<dynamic> sitterServicesBedGarden = [];
  bool isLoadingServices = false;
  String? servicesError;

  @override
  void initState() {
    super.initState();

    // Determine which tab to show based on existing selections
    final state = ServiceSelectionState();
    final hasPottedSelection = state.selectedPottedOption != null;
    final hasBedGardenSelection = state.bedGardenOption != null;

    // Check for additional services to determine the most relevant tab
    final hasPottedAdditionalServices =
        state.indoorPottedAdditionalServices.isNotEmpty ||
        state.outdoorPottedAdditionalServices.isNotEmpty;
    final hasBedGardenAdditionalServices =
        state.outdoorGardenAdditionalServices.isNotEmpty ||
        state.outdoorBedAdditionalServices.isNotEmpty;

    // Priority logic: If both categories have services, show the one with more services
    if (hasPottedSelection && hasBedGardenSelection) {
      final pottedServicesCount =
          (hasPottedSelection ? 1 : 0) +
          state.indoorPottedAdditionalServices.length +
          state.outdoorPottedAdditionalServices.length;
      final bedGardenServicesCount =
          (hasBedGardenSelection ? 1 : 0) +
          state.outdoorGardenAdditionalServices.length +
          state.outdoorBedAdditionalServices.length;

      isPotted = pottedServicesCount >= bedGardenServicesCount;

      print(
        '🔄 BookAgain: Both service types found - Potted: $pottedServicesCount, BedGarden: $bedGardenServicesCount, Showing: ${isPotted ? "Potted" : "BedGarden"}',
      );
    } else if (hasPottedSelection || hasPottedAdditionalServices) {
      isPotted = true;
      print(
        '🔄 BookAgain: Showing Potted tab - Main: $hasPottedSelection, Additional: $hasPottedAdditionalServices',
      );
    } else if (hasBedGardenSelection || hasBedGardenAdditionalServices) {
      isPotted = false;
      print(
        '🔄 BookAgain: Showing BedGarden tab - Main: $hasBedGardenSelection, Additional: $hasBedGardenAdditionalServices',
      );
    } else {
      isPotted = true; // Default to potted
      print('🔄 BookAgain: No services found, defaulting to Potted tab');
    }

    // Debug: Print all restored services
    print('📋 BookAgain Services Restored:');
    print(
      '  • Indoor Potted: ${state.indoorPottedAdditionalServices.length} services',
    );
    print(
      '  • Outdoor Potted: ${state.outdoorPottedAdditionalServices.length} services',
    );
    print(
      '  • Outdoor Garden: ${state.outdoorGardenAdditionalServices.length} services',
    );
    print(
      '  • Outdoor Beds: ${state.outdoorBedAdditionalServices.length} services',
    );

    _fetchSitterServices();
  }

  Future<void> _fetchSitterServices() async {
    setState(() {
      isLoadingServices = true;
      servicesError = null;
    });
    final result = await _serviceLocationService
        .fetchGroupedServiceLocationsForSitter(
          ServiceSelectionState().sitterId,
        );

    if (result['success'] == true) {
      List<dynamic> sitterServicesList = result['data'];

      print("sitterServicesList");
      print(sitterServicesList);

      List<dynamic> sitterServicesPottedList =
          sitterServicesList
              .where((service) => service['type'] == 'plant')
              .toList();
      List<dynamic> sitterServicesBedGardenList =
          sitterServicesList
              .where((service) => service['type'] == 'square-feet')
              .toList();

      // print(sitterServicesPottedList);

      List<dynamic> sitterServicesPottedListForWatering =
          sitterServicesPottedList.isEmpty
              ? []
              : sitterServicesPottedList
                  .where((service) => service['_id'] == 'plant')
                  .toList()[0]['locations'];
      List<dynamic> sitterServicesPottedListForPotted =
          sitterServicesBedGardenList.isEmpty
              ? []
              : sitterServicesBedGardenList
                  .where((service) => service['_id'] == 'square-feet')
                  .toList()[0]['locations'];

      if (!mounted) return;

      setState(() {
        sitterServices = sitterServicesList;
        sitterServicesPotted = sitterServicesPottedListForWatering;
        sitterServicesBedGarden = sitterServicesPottedListForPotted;
        isLoadingServices = false;
      });
    } else {
      setState(() {
        servicesError = result['message'] ?? 'Failed to fetch services';
        isLoadingServices = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return PopScope(
      canPop: true,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: screenWidth * 0.03),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                AppointmentHeader(
                  title: 'REQUEST SERVICES',
                  currentStep: 3,
                  totalSteps: 6,
                  screenHeight: screenHeight,
                  icon: Icons.settings,
                ),
                _buildTabSwitcher(screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.02),
                if (isLoadingServices)
                  const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (servicesError != null)
                  Expanded(
                    child: Center(
                      child: Text(
                        servicesError!,
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: SizedBox(
                      height: screenHeight * 0.7,
                      child: IndexedStack(
                        index: isPotted ? 0 : 1,
                        children: [
                          PottedPlants(
                            services: sitterServicesPotted,
                            allServices: sitterServices,
                            selectedItems: const [],
                            onSelectionChanged: (_) {},
                          ),
                          BedGarden(
                            services: sitterServicesBedGarden,
                            allServices: sitterServices,
                            selectedItems: const [],
                            onSelectionChanged: (_) {},
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabSwitcher(double screenWidth, double screenHeight) {
    return Container(
      width: screenWidth * 0.85,
      height: screenHeight * 0.08,
      margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.075),
      padding: EdgeInsets.all(screenWidth * 0.01),
      decoration: BoxDecoration(
        color: AppColors.neutralBeige,
        borderRadius: BorderRadius.circular(screenWidth * 0.045),
        border: Border.all(
          color: AppColors.darkGreen.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildTabButton('Potted', isPotted),
          _buildTabButton('Bed & Garden', !isPotted),
        ],
      ),
    );
  }

  Widget _buildTabButton(String text, bool isSelected) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            isPotted = (text == 'Potted');
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          margin: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.008,
            vertical: screenWidth * 0.008,
          ),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.darkGreen : Colors.transparent,
            borderRadius: BorderRadius.circular(screenWidth * 0.035),
            boxShadow:
                isSelected
                    ? [
                      BoxShadow(
                        color: AppColors.darkGreen.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ]
                    : null,
          ),
          child: Text(
            text,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.darkGray,
              fontFamily: isSelected ? 'Outfit-SemiBold' : 'Outfit-Medium',
              fontSize: 15,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
