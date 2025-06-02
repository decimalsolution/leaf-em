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
  List<String> selectedIndoorPottedServices = [];
  List<String> selectedOutdoorPottedServices = [];
  int numberOfIndoorPlants = 0;
  int numberOfOutdoorPlants = 0;
  double indoorPottedServicesCost = 0.0;
  double outdoorPottedServicesCost = 0.0;
  double totalPottedCost = 0.0;

  // Data for BedGarden
  String? selectedBedGardenOption;
  double bedGardenWateringCost = 0.0;
  List<String> selectedIndoorBedGardenServices = [];
  List<String> selectedOutdoorBedGardenServices = [];
  double indoorBedGardenArea = 0.0;
  double outdoorBedGardenArea = 0.0;
  double indoorBedGardenServicesCost = 0.0;
  double outdoorBedGardenServicesCost = 0.0;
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
    selectedIndoorPottedServices = [];
    selectedOutdoorPottedServices = [];
    numberOfIndoorPlants = 0;
    numberOfOutdoorPlants = 0;
    indoorPottedServicesCost = 0.0;
    outdoorPottedServicesCost = 0.0;
    totalPottedCost = 0.0;

    selectedBedGardenOption = null;
    bedGardenWateringCost = 0.0;
    selectedIndoorBedGardenServices = [];
    selectedOutdoorBedGardenServices = [];
    indoorBedGardenArea = 0.0;
    outdoorBedGardenArea = 0.0;
    indoorBedGardenServicesCost = 0.0;
    outdoorBedGardenServicesCost = 0.0;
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
