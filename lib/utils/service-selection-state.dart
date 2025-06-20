import 'package:flutter/material.dart';

class ServiceSelectionState {
  static final ServiceSelectionState _instance =
      ServiceSelectionState._internal();
  factory ServiceSelectionState() => _instance;
  ServiceSelectionState._internal();

  // Data for general selections
  List<String> selectedPotted = [];
  List<String> selectedBedGarden = [];
  String sitterId = '';

  DateTimeRange selectedDateRange = DateTimeRange(
    start: DateTime.now(),
    end: DateTime.now(),
  );
  TimeOfDay startTime = const TimeOfDay(hour: 12, minute: 0);
  TimeOfDay endTime = const TimeOfDay(hour: 13, minute: 0);
  bool isRecurring = false;
  String? recurrencePattern = '';
  String? endCondition = '';
  DateTime? selectedEndDate;
  int? occurrenceCount;

  // Location
  dynamic selectedLocation;

  // Data for PottedPlants
  dynamic selectedPottedPlantOption;
  double wateringCost = 0.0;
  List<dynamic> selectedAdditionalServices = [];
  int numberOfPlantsForAdditionalServices = 0;
  double additionalServicesCost = 0.0;
  double totalPottedCost = 0.0;
  // Data for BedGarden
  dynamic selectedBedGardenOption;
  double bedGardenWateringCost = 0.0;
  List<dynamic> selectedBedGardenAdditionalServices = [];
  double areaForAdditionalServices = 0.0;
  double bedGardenAdditionalServicesCost = 0.0;
  double totalBedGardenCost = 0.0;

  DateTime selectedDate = DateTime.now().add(Duration(days: 1));
  DateTime? originalAppointmentDate;
  List<dynamic> selectedChemicalEquipment = [];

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

    selectedChemicalEquipment = [];
    sitterId = '';
    selectedLocation = null;

    selectedDateRange = DateTimeRange(
      start: DateTime.now(),
      end: DateTime.now(),
    );
    startTime = const TimeOfDay(hour: 12, minute: 0);
    endTime = const TimeOfDay(hour: 13, minute: 0);
    isRecurring = false;
    recurrencePattern = '';
    endCondition = '';
    selectedEndDate = null;
    occurrenceCount = null;

    selectedDate = DateTime.now().add(Duration(days: 1));
    originalAppointmentDate = null;
  }
}
