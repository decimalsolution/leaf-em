import 'dart:io';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/plant-models/plant.dart';
import 'package:leaf_em/parent-pages/add-new-plant.dart';

class SelectPlants extends StatefulWidget {
  final List<Plant> availablePlants;

  const SelectPlants({super.key, required this.availablePlants});

  @override
  State<SelectPlants> createState() => _SelectPlantsState();
}

class _SelectPlantsState extends State<SelectPlants> {
  late List<Plant> plants;
  List<Plant> selectedPlants = [];

  @override
  void initState() {
    super.initState();
    // Use the plants passed from MyPlants screen
    plants = widget.availablePlants;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        backgroundColor: Colors.green[900],
        title: Text(
          'Select Plants',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: size.width * 0.06),
            child: FloatingActionButton(
              heroTag: 'add-plant',
              mini: true,
              backgroundColor: Color(0xFFED6653),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(size.width * 0.1),
              ),
              onPressed: () async {
                final Plant? newPlant = await Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (context) => AddNewPlant()));
                if (newPlant != null) {
                  setState(() {
                    plants.add(newPlant);
                  });
                }
              },
              child: Icon(Icons.add, color: Colors.white),
            ),
          ),
        ],
      ),
      floatingActionButton:
          selectedPlants.isNotEmpty
              ? FloatingActionButton.extended(
                onPressed: () {
                  // Return the selected plants to the calling screen
                  Navigator.of(context).pop(selectedPlants);
                },
                backgroundColor: AppColors.primaryButton,
                label: Text('Confirm Selection (${selectedPlants.length})'),
                icon: Icon(Icons.check),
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
            backgroundColor: Color(0xFFED6653),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(size.width * 0.1),
            ),
            onPressed: () async {
              final Plant? newPlant = await Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (context) => AddNewPlant()));
              if (newPlant != null) {
                setState(() {
                  plants.add(newPlant);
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
    );
  }
}
