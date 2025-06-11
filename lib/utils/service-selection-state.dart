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
  List<dynamic> selectedAdditionalServices = [];
  int numberOfPlantsForAdditionalServices = 0;
  double additionalServicesCost = 0.0;
  double totalPottedCost = 0.0;
  // Data for BedGarden
  String? selectedBedGardenOption;
  double bedGardenWateringCost = 0.0;
  List<dynamic> selectedBedGardenAdditionalServices = [];
  double areaForAdditionalServices = 0.0;
  double bedGardenAdditionalServicesCost = 0.0;
  double totalBedGardenCost = 0.0;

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
  }
}
