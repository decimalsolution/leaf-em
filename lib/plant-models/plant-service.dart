import 'dart:developer' as developer;
import 'package:leaf_em/plant-models/plant.dart';

class PlantService {
  PlantService._internal() {
    developer.log('PlantService initialized with ${plants.length} plants');
  }
  static final PlantService _instance = PlantService._internal();
  factory PlantService() {
    developer.log(
      'PlantService factory called, instance has ${_instance.plants.length} plants',
    );
    return _instance;
  }
  List<Plant> plants = [];
  void addPlant(Plant plant) {
    plants.add(plant);
    developer.log('Plant added: ${plant.name}. Total plants: ${plants.length}');
  }

  void removePlant(Plant plant) {
    plants.remove(plant);
    developer.log(
      'Plant removed: ${plant.name}. Total plants: ${plants.length}',
    );
  }

  void updatePlant(Plant oldPlant, Plant newPlant) {
    final index = plants.indexOf(oldPlant);
    if (index != -1) {
      plants[index] = newPlant;
      developer.log('Plant updated: ${newPlant.name}');
    } else {
      developer.log('Failed to update plant: ${oldPlant.name} not found');
    }
  }
}
