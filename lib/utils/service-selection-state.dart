class ServiceSelectionState {
  static final ServiceSelectionState _instance =
      ServiceSelectionState._internal();

  factory ServiceSelectionState() => _instance;

  ServiceSelectionState._internal();

  List<String> selectedPotted = [];
  List<String> selectedBedGarden = [];
}
