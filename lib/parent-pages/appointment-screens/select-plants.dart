import 'dart:developer' as developer;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-equipment.dart';
import 'package:leaf_em/plant-models/plant-service.dart';
import 'package:leaf_em/plant-models/plant.dart';
import 'package:leaf_em/parent-pages/add-new-plant.dart';

class SelectPlants extends StatefulWidget {
  const SelectPlants({super.key});

  @override
  State<SelectPlants> createState() => _SelectPlantsState();
}

class _SelectPlantsState extends State<SelectPlants> {
  final PlantService _plantService = PlantService();
  late List<Plant> plants;
  List<Plant> selectedPlants = [];

  @override
  void initState() {
    super.initState();
    plants = _plantService.plants;
    developer.log("SelectPlants initialized with ${plants.length} plants");
  }

  void _refreshPlants() {
    setState(() {
      plants = _plantService.plants;
      developer.log("Plants refreshed, now have ${plants.length} plants");
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _refreshPlants();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        titleSpacing: -size.width * 0.03,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop(selectedPlants);
          },
        ),
        title: Text(
          'Select Plants',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        // actions: [
        //   Padding(
        //     padding: EdgeInsets.only(right: size.width * 0.06),
        //     child: FloatingActionButton(
        //       heroTag: 'add-plant',
        //       mini: true,
        //       backgroundColor: Color(0xFFED6653),
        //       shape: RoundedRectangleBorder(
        //         borderRadius: BorderRadius.circular(size.width * 0.1),
        //       ),
        //       onPressed: () async {
        //         final Plant? newPlant = await Navigator.of(
        //           context,
        //         ).push(MaterialPageRoute(builder: (context) => AddNewPlant()));
        //         if (newPlant != null) {
        //           setState(() {
        //             _plantService.addPlant(newPlant);
        //             _refreshPlants();
        //           });
        //         }
        //       },
        //       child: Icon(Icons.add, color: Colors.white),
        //     ),
        //   ),
        // ],
      ),
      floatingActionButton:
          selectedPlants.isNotEmpty
              ? FloatingActionButton.extended(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => AppointmentEquipment(),
                    ),
                  );
                },
                backgroundColor: AppColors.primaryButton,
                label: Text(
                  'Confirm Selection (${selectedPlants.length})',
                  style: TextStyle(
                    fontFamily: 'Outfit-Bold',
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                icon: Icon(Icons.check, color: Colors.white),
              )
              : null,
      body: SafeArea(
        child: plants.isEmpty ? _buildEmptyState(size) : _buildPlantList(size),
      ),
    );
  }

  Widget _buildEmptyState(Size size) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/plant.png',
            width: size.width * 0.65,
            height: size.height * 0.3,
            fit: BoxFit.contain,
          ),
          Text(
            'You don\'t have any plants \n yet!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontFamily: 'Unbounded-Bold',
              color: AppColors.mediumGreen,
            ),
          ),
          SizedBox(height: size.height * 0.02),
          Text(
            'Add a plant to get started',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontFamily: 'Unbounded-Bold',
              color: AppColors.mediumGreen,
            ),
          ),
          SizedBox(height: size.height * 0.02),
          FloatingActionButton(
            heroTag: 'add-plant-from-body',
            mini: false,
            backgroundColor: AppColors.coral,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(size.width * 0.1),
            ),
            onPressed: () async {
              final Plant? newPlant = await Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (context) => AddNewPlant()));
              if (newPlant != null) {
                setState(() {
                  _plantService.addPlant(newPlant);
                  _refreshPlants();
                });
              }
            },
            child: Icon(Icons.add, color: Colors.white, size: size.width * 0.1),
          ),
        ],
      ),
    );
  }

  Widget _buildPlantList(Size size) {
    return Padding(
      padding: EdgeInsets.all(size.width * 0.03),
      child: Column(
        children: [
          // Padding(
          //   padding: EdgeInsets.only(bottom: 8),
          //   child: Text(
          //     "Plants available: ${plants.length}",
          //     style: TextStyle(
          //       fontFamily: 'Outfit',
          //       fontSize: 14,
          //       color: Colors.grey[600],
          //     ),
          //   ),
          // ),
          Expanded(
            child: ListView.builder(
              itemCount: plants.length,
              itemBuilder: (context, index) {
                final plant = plants[index];
                final bool isSelected = selectedPlants.contains(plant);

                return Card(
                  margin: EdgeInsets.symmetric(vertical: 8),
                  color: isSelected ? Color(0xFFE0F2F1) : Color(0xFFF6F2EB),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(size.width * 0.03),
                    side:
                        isSelected
                            ? BorderSide(color: AppColors.mediumGreen, width: 2)
                            : BorderSide.none,
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.all(8),
                    leading: ClipOval(
                      child: Container(
                        width: size.width * 0.12,
                        height: size.width * 0.12,
                        color: Colors.grey[200],
                        child:
                            plant.imagePath != null
                                ? Image.file(
                                  File(plant.imagePath!),
                                  fit: BoxFit.cover,
                                )
                                : Icon(
                                  Icons.spa,
                                  size: size.width * 0.08,
                                  color: AppColors.mediumGreen,
                                ),
                      ),
                    ),
                    title: Text(
                      plant.name,
                      style: TextStyle(fontFamily: 'Outfit-Bold', fontSize: 16),
                    ),
                    subtitle: Text(
                      plant.description,
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Checkbox(
                      value: isSelected,
                      activeColor: AppColors.primaryButton,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      onChanged: (bool? value) {
                        setState(() {
                          if (value == true) {
                            selectedPlants.add(plant);
                          } else {
                            selectedPlants.remove(plant);
                          }
                        });
                      },
                    ),
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          selectedPlants.remove(plant);
                        } else {
                          selectedPlants.add(plant);
                        }
                      });
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
