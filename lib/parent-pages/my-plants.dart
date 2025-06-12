import 'dart:developer' as developer;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/plant-models/edit-plant-info.dart';
import 'package:leaf_em/plant-models/plant-service.dart';
import 'package:leaf_em/plant-models/plant.dart';
import 'package:leaf_em/plant-models/plant-details.dart';
import 'package:leaf_em/parent-pages/add-new-plant.dart';

class MyPlants extends StatefulWidget {
  const MyPlants({super.key});

  @override
  State<MyPlants> createState() => _MyPlantsState();
}

class _MyPlantsState extends State<MyPlants> {
  final PlantService _plantService = PlantService();
  late List<Plant> plants;

  @override
  void initState() {
    super.initState();
    plants = _plantService.plants;
    developer.log("MyPlants initialized with ${plants.length} plants");
  }

  void _refreshPlants() {
    setState(() {
      plants = _plantService.plants;
      developer.log(
        "Plants refreshed in MyPlants, now have ${plants.length} plants",
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _refreshPlants();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.darkGreen,
        title: Text(
          'My Plants',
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
                    _plantService.addPlant(newPlant);
                    _refreshPlants();
                  });
                }
              },
              child: Icon(Icons.add, color: Colors.white),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child:
                  plants.isEmpty
                      ? _buildEmptyState(size)
                      : _buildPlantGrid(size),
            ),
          ],
        ),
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

  Widget _buildPlantGrid(Size size) {
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.all(size.width * 0.04),
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: size.width * 0.04,
              mainAxisSpacing: size.width * 0.04,
              childAspectRatio: 0.8,
            ),
            itemCount: plants.length,
            itemBuilder: (context, index) {
              final plant = plants[index];
              return _buildPlantCard(plant, size);
            },
          ),
        ),
        Positioned(
          bottom: size.height * 0.02,
          left: size.width * 0.35,
          child: Column(
            children: [
              FloatingActionButton(
                heroTag: 'add-plant-from-grid',
                backgroundColor: Color(0xFFED6653),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(size.width * 0.1),
                ),
                onPressed: () async {
                  final Plant? newPlant = await Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => AddNewPlant()),
                  );
                  if (newPlant != null) {
                    setState(() {
                      // Use the service instead of direct list manipulation
                      _plantService.addPlant(newPlant);
                      _refreshPlants();
                    });
                  }
                },
                child: Icon(Icons.add, color: Colors.white),
              ),
              SizedBox(height: size.height * 0.02),
              Text(
                'Add More Plants',
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Unbounded-Bold',
                  color: AppColors.mediumGreen,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlantCard(Plant plant, Size size) {
    final double screenWidth = size.width;
    final double screenHeight = size.height;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder:
                (context) => PlantDetailScreen(
                  plant: plant,
                  onDelete: (plant) {
                    setState(() {
                      _plantService.removePlant(plant);
                      _refreshPlants();
                    });
                  },
                  onUpdate: (updatedPlant) {
                    setState(() {
                      _plantService.updatePlant(plant, updatedPlant);
                      _refreshPlants();
                    });
                  },
                ),
          ),
        );
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.04),
        ),
        color: Colors.white,
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.03),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                plant.name.toUpperCase(),
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.justify,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit-Bold',
                  color: Colors.black87,
                ),
              ),
              if (plant.description.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: screenHeight * 0.005),
                  child: Text(
                    plant.description,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.justify,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'Outfit',
                      color: Colors.black54,
                    ),
                  ),
                ),
              SizedBox(height: screenHeight * 0.015),
              ClipOval(
                child: Container(
                  width: screenWidth * 0.2,
                  height: screenWidth * 0.2,
                  color: Colors.grey[200],
                  child:
                      plant.imagePath != null
                          ? Image.file(
                            File(plant.imagePath!),
                            fit: BoxFit.cover,
                            errorBuilder:
                                (context, error, stackTrace) => Icon(
                                  Icons.spa,
                                  size: screenWidth * 0.1,
                                  color: AppColors.mediumGreen,
                                ),
                          )
                          : Icon(
                            Icons.spa,
                            size: screenWidth * 0.1,
                            color: AppColors.mediumGreen,
                          ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder:
                              (context) => PlantDetailScreen(
                                plant: plant,
                                onDelete: (plant) {
                                  setState(() {
                                    _plantService.removePlant(plant);
                                    _refreshPlants();
                                  });
                                },
                                onUpdate: (updatedPlant) {
                                  setState(() {
                                    _plantService.updatePlant(
                                      plant,
                                      updatedPlant,
                                    );
                                    _refreshPlants();
                                  });
                                },
                              ),
                        ),
                      );
                    },
                    icon: Icon(
                      Icons.remove_red_eye_outlined,
                      size: screenWidth * 0.06,
                      color: AppColors.primaryButton,
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  IconButton(
                    onPressed: () async {
                      final updatedPlant = await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => EditPlantInfo(plant: plant),
                        ),
                      );
                      if (updatedPlant != null) {
                        setState(() {
                          _plantService.updatePlant(plant, updatedPlant);
                          _refreshPlants();
                        });
                      }
                    },
                    icon: Icon(
                      Icons.edit_outlined,
                      size: screenWidth * 0.06,
                      color: AppColors.primaryButton,
                    ),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
