import 'package:flutter/material.dart';
import 'package:leaf_em/plant-models/plant.dart';

class ServiceSelectionState {
  static final ServiceSelectionState _instance =
      ServiceSelectionState._internal();
  factory ServiceSelectionState() => _instance;
  ServiceSelectionState._internal();

  // General
  String sitterId = '';
  // Selected plants
  List<Plant> selectedPlants = [];

  /// Scheduling
  TimeOfDay startTime = const TimeOfDay(hour: 05, minute: 0);
  TimeOfDay endTime = const TimeOfDay(hour: 20, minute: 0);
  bool isRecurring = false;
  String? recurrencePattern = '';
  String? endCondition = '';
  DateTime? selectedEndDate;
  int? occurrenceCount;

  // Day selection for recurring appointments
  List<int> selectedWeeklyDays = []; // For Weekly and Every Other Week
  List<int> selectedTwiceWeeklyDays = []; // For Twice a Week
  int? monthlyDate = 1; // Date of month (1-31) for monthly appointments

  // Location
  dynamic selectedLocation;

  // Data for PottedPlants (separated into indoor and outdoor)
  dynamic selectedPottedOption;
  double pottedWateringCost = 0.0;

  // Indoor Potted Services
  List<dynamic> indoorPottedAdditionalServices = [];
  int indoorPottedAdditionalServicesPlantCount = 0;
  double indoorPottedAdditionalServicesCost = 0.0;

  // Outdoor Potted Services
  List<dynamic> outdoorPottedAdditionalServices = [];
  int outdoorPottedAdditionalServicesPlantCount = 0;
  double outdoorPottedAdditionalServicesCost = 0.0;

  // Combined potted services (for backward compatibility and summary)
  List<dynamic> pottedAdditionalServices = [];
  int pottedAdditionalServicesPlantCount = 0;
  double pottedAdditionalServicesCost = 0.0;
  double totalPottedCost = 0.0;

  // Data for BedGarden (separated into outdoor garden and outdoor bed)
  dynamic bedGardenOption;
  double bedGardenWateringCost = 0.0;

  // Outdoor Garden Services
  List<dynamic> outdoorGardenAdditionalServices = [];
  double outdoorGardenAdditionalServicesArea = 0.0;
  double outdoorGardenAdditionalServicesCost = 0.0;

  // Outdoor Bed Services
  List<dynamic> outdoorBedAdditionalServices = [];
  double outdoorBedAdditionalServicesArea = 0.0;
  double outdoorBedAdditionalServicesCost = 0.0;

  // Combined bed garden services (for backward compatibility and summary)
  List<dynamic> bedGardenAdditionalServices = [];
  double bedGardenAdditionalServicesArea = 0.0;
  double bedGardenAdditionalServicesCost = 0.0;
  double totalBedGardenCost = 0.0;

  DateTime selectedDate = DateTime.now().add(Duration(days: 1));
  DateTime? originalAppointmentDate;
  List<dynamic> chemicalEquipment = [];
  List<String> customChemicalEquipment = [];

  // Method to update combined potted services
  void updateCombinedPottedServices() {
    pottedAdditionalServices = [
      ...indoorPottedAdditionalServices,
      ...outdoorPottedAdditionalServices,
    ];
    pottedAdditionalServicesPlantCount =
        indoorPottedAdditionalServicesPlantCount +
        outdoorPottedAdditionalServicesPlantCount;
    pottedAdditionalServicesCost =
        indoorPottedAdditionalServicesCost +
        outdoorPottedAdditionalServicesCost;
    totalPottedCost = pottedWateringCost + pottedAdditionalServicesCost;
  }

  // Method to update combined bed garden services
  void updateCombinedBedGardenServices() {
    bedGardenAdditionalServices = [
      ...outdoorGardenAdditionalServices,
      ...outdoorBedAdditionalServices,
    ];
    bedGardenAdditionalServicesArea =
        outdoorGardenAdditionalServicesArea + outdoorBedAdditionalServicesArea;
    bedGardenAdditionalServicesCost =
        outdoorGardenAdditionalServicesCost + outdoorBedAdditionalServicesCost;
    totalBedGardenCost =
        bedGardenWateringCost + bedGardenAdditionalServicesCost;
  }

  // Method to get overall cost from both tabs
  double get overallCost => totalPottedCost + totalBedGardenCost;

  // Helper methods for plant selection
  bool isPlantSelected(Plant plant) {
    return selectedPlants.any((p) => p.id == plant.id);
  }

  void togglePlantSelection(Plant plant) {
    final existingPlant =
        selectedPlants.where((p) => p.id == plant.id).firstOrNull;

    if (existingPlant != null) {
      selectedPlants.remove(existingPlant);
    } else {
      selectedPlants.add(plant);
    }
  }

  void clearPlantSelections() {
    selectedPlants.clear();
  }

  void clearSelections() {
    selectedPottedOption = null;
    pottedWateringCost = 0.0;

    // Clear indoor potted
    indoorPottedAdditionalServices = [];
    indoorPottedAdditionalServicesPlantCount = 0;
    indoorPottedAdditionalServicesCost = 0.0;

    // Clear outdoor potted
    outdoorPottedAdditionalServices = [];
    outdoorPottedAdditionalServicesPlantCount = 0;
    outdoorPottedAdditionalServicesCost = 0.0;

    // Clear combined potted
    pottedAdditionalServices = [];
    pottedAdditionalServicesPlantCount = 0;
    pottedAdditionalServicesCost = 0.0;
    totalPottedCost = 0.0;

    bedGardenOption = null;
    bedGardenWateringCost = 0.0;

    // Clear outdoor garden
    outdoorGardenAdditionalServices = [];
    outdoorGardenAdditionalServicesArea = 0.0;
    outdoorGardenAdditionalServicesCost = 0.0;

    // Clear outdoor bed
    outdoorBedAdditionalServices = [];
    outdoorBedAdditionalServicesArea = 0.0;
    outdoorBedAdditionalServicesCost = 0.0;

    // Clear combined bed garden
    bedGardenAdditionalServices = [];
    bedGardenAdditionalServicesArea = 0.0;
    bedGardenAdditionalServicesCost = 0.0;
    totalBedGardenCost = 0.0;

    chemicalEquipment = [];
    customChemicalEquipment = [];
    selectedPlants = [];
    sitterId = '';
    selectedLocation = null;

    startTime = const TimeOfDay(hour: 05, minute: 0);
    endTime = const TimeOfDay(hour: 20, minute: 0);
    isRecurring = false;
    recurrencePattern = '';
    endCondition = '';
    selectedEndDate = null;
    occurrenceCount = null;

    // Clear day selection
    selectedWeeklyDays = [];
    selectedTwiceWeeklyDays = [];
    monthlyDate = 1;

    selectedDate = DateTime.now().add(Duration(days: 1));
    originalAppointmentDate = null;
  }
}
