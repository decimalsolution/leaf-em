import 'package:flutter/material.dart';

class ServiceSelectionState {
  static final ServiceSelectionState _instance =
      ServiceSelectionState._internal();
  factory ServiceSelectionState() => _instance;
  ServiceSelectionState._internal();

  // Data for general selections
  List<String> selectedPotted = [];
  List<String> selectedBedGarden = [];

  // Data for PottedPlants
  String? selectedPottedPlantOption;
  double wateringCost = 0.0;
  List<String> selectedAdditionalServices = [];
  int numberOfPlantsForAdditionalServices = 0;
  double additionalServicesCost = 0.0;
  double totalPottedCost = 0.0;
  // Data for BedGarden
  String? selectedBedGardenOption;
  double bedGardenWateringCost = 0.0;
  List<String> selectedBedGardenAdditionalServices = [];
  double areaForAdditionalServices = 0.0;
  double bedGardenAdditionalServicesCost = 0.0;
  double totalBedGardenCost = 0.0;

  // Data from Bookappointment screen
  List<String> selectedServices = [];
  String selectedLocation = "Location";

  // Data from AppointmentEquipment screen
  Map<String, bool> equipmentSelections = {
    'Watering Can': false,
    'Plant Mister': false,
    'Pruning Shears': false,
    'Garden Gloves': false,
    'Trowel': false,
    'Plant Stakes': false,
    'Fertilizer': false,
    'Pesticides': false,
    'Fungicides': false,
    'Potting Soil': false,
  };

  // Data from AppointmentDateTime screen
  DateTimeRange dateRange = DateTimeRange(
    start: DateTime.now(),
    end: DateTime.now(),
  );
  TimeOfDay startTime = const TimeOfDay(hour: 12, minute: 0);
  TimeOfDay endTime = const TimeOfDay(hour: 13, minute: 0);
  bool isRecurring = false;
  String? recurrencePattern;
  String? endCondition;
  DateTime? selectedEndDate;
  int? occurrenceCount;

  void clearSelections() {
    selectedPotted = [];
    selectedBedGarden = [];
    selectedPottedPlantOption = null;
    wateringCost = 0.0;
    selectedAdditionalServices = [];
    numberOfPlantsForAdditionalServices = 0;
    additionalServicesCost = 0.0;
    totalPottedCost = 0.0;

    selectedBedGardenOption = null;
    bedGardenWateringCost = 0.0;
    selectedBedGardenAdditionalServices = [];
    areaForAdditionalServices = 0.0;
    bedGardenAdditionalServicesCost = 0.0;
    totalBedGardenCost = 0.0;

    selectedServices = [];
    selectedLocation = "Location";

    equipmentSelections = {
      'Watering Can': false,
      'Plant Mister': false,
      'Pruning Shears': false,
      'Garden Gloves': false,
      'Trowel': false,
      'Plant Stakes': false,
      'Fertilizer': false,
      'Pesticides': false,
      'Fungicides': false,
      'Potting Soil': false,
    };

    dateRange = DateTimeRange(start: DateTime.now(), end: DateTime.now());
    startTime = const TimeOfDay(hour: 12, minute: 0);
    endTime = const TimeOfDay(hour: 13, minute: 0);
    isRecurring = false;
    recurrencePattern = null;
    endCondition = null;
    selectedEndDate = null;
    occurrenceCount = null;
  }
}
