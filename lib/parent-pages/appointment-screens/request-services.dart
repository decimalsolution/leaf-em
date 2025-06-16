import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/models/group-service-location.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/tab-pages/bed-garden.dart';
import 'package:leaf_em/tab-pages/potted-plants.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:leaf_em/services/service_location_service.dart';

class RequestServices extends StatefulWidget {
  final String sitterId;
  const RequestServices({super.key, required this.sitterId});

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
    ServiceSelectionState().sitterId = widget.sitterId;
    final hasPottedSelection =
        ServiceSelectionState().selectedPottedPlantOption != null;
    if (hasPottedSelection) {
      isPotted = true;
    }
    _fetchSitterServices();
  }

  @override
  void dispose() {
    ServiceSelectionState().clearSelections();
    super.dispose();
  }

  Future<void> _fetchSitterServices() async {
    setState(() {
      isLoadingServices = true;
      servicesError = null;
    });
    final result = await _serviceLocationService
        .fetchGroupedServiceLocationsForSitter(widget.sitterId);

    if (result['success'] == true) {
      List<dynamic> sitterServicesList = result['data'];
      List<dynamic> sitterServicesPottedList =
          sitterServicesList
              .where((service) => service['type'] == 'plant')
              .toList();
      List<dynamic> sitterServicesBedGardenList =
          sitterServicesList
              .where((service) => service['type'] == 'square-feet')
              .toList();

      if (!mounted) return;

      setState(() {
        sitterServices = sitterServicesList;
        sitterServicesPotted =
            sitterServicesPottedList.isEmpty
                ? []
                : sitterServicesPottedList[0]['locations'];
        sitterServicesBedGarden =
            sitterServicesBedGardenList.isEmpty
                ? []
                : sitterServicesBedGardenList[0]['locations'];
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
            padding: EdgeInsets.all(screenWidth * 0.03),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'REQUEST SERVICES',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.lightGreen,
                    fontFamily: 'Unbounded-Bold',
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                ProgressDivider(currentStep: 2, totalSteps: 6),
                SizedBox(height: screenHeight * 0.02),
                Center(
                  child: Container(
                    width: screenWidth * 0.8,
                    height: screenHeight * 0.075,
                    margin: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.07,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(screenWidth * 0.04),
                    ),
                    child: Row(
                      children: [
                        _buildTabButton('Potted', isPotted),
                        _buildTabButton('Bed & Garden', !isPotted),
                      ],
                    ),
                  ),
                ),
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
                            selectedItems:
                                ServiceSelectionState().selectedPotted,
                            onSelectionChanged: (items) {
                              ServiceSelectionState().selectedPotted = items;
                            },
                          ),
                          BedGarden(
                            services: sitterServicesBedGarden,
                            allServices: sitterServices,
                            selectedItems:
                                ServiceSelectionState().selectedBedGarden,
                            onSelectionChanged: (items) {
                              ServiceSelectionState().selectedBedGarden = items;
                            },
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

  Widget _buildTabButton(String text, bool isSelected) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            isPotted = (text == 'Potted');
          });
        },
        child: Container(
          margin: EdgeInsets.all(screenWidth * 0.02),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.darkGreen : Colors.white,
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
            border: Border.all(
              color: isSelected ? Colors.white : AppColors.primaryButton,
              width: isSelected ? screenWidth * 0.005 : screenWidth * 0.002,
            ),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black,
              fontFamily: isSelected ? 'Outfit-Medium' : 'Outfit-Thin',
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
