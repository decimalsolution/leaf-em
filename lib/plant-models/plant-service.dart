import 'dart:developer' as developer;
import 'package:leaf_em/plant-models/plant.dart';

class PlantService {
  PlantService._internal() {}
  static final PlantService _instance = PlantService._internal();
  factory PlantService() {
    return _instance;
  }
  List<Plant> plants = [];
  void addPlant(Plant plant) {
    plants.add(plant);
  }

  void removePlant(Plant plant) {
    plants.remove(plant);
  }

  void updatePlant(Plant oldPlant, Plant newPlant) {
    final index = plants.indexOf(oldPlant);
    if (index != -1) {
      plants[index] = newPlant;
    } else {}
  }
}
