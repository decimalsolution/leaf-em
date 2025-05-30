import 'dart:developer' as developer;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-equipment.dart';
import 'package:leaf_em/plant-models/plant-service.dart';
import 'package:leaf_em/plant-models/plant.dart';
import 'package:leaf_em/widgets/progress-divider.dart';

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

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AppointmentEquipment(),
            ),
          );
        },
        backgroundColor: AppColors.primaryButton,
        label: Text(
          selectedPlants.isNotEmpty ? 'Continue' : 'Skip',
          style: TextStyle(
            fontFamily: 'Outfit-Bold',
            fontSize: 16,
            color: Colors.white,
          ),
        ),
        icon: Icon(
          selectedPlants.isNotEmpty ? Icons.check : Icons.skip_next,
          color: Colors.white,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header section with fixed height
            Container(
              padding: EdgeInsets.all(size.width * 0.03),
              child: Column(
                children: [
                  Text(
                    'Select Plants',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.lightGreen,
                      fontFamily: 'Unbounded-Medium',
                    ),
                  ),
                  SizedBox(height: size.height * 0.01),
                  ProgressDivider(currentStep: 3, totalSteps: 6),
                  SizedBox(height: size.height * 0.02),
                ],
              ),
            ),
            // Content section that takes remaining space
            Expanded(
              child:
                  plants.isEmpty
                      ? _buildEmptyState(size)
                      : _buildPlantList(size),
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
          SizedBox(height: size.height * 0.02),
          Text(
            'You don\'t have any plants \n yet!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontFamily: 'Unbounded-Bold',
              color: AppColors.mediumGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlantList(Size size) {
    return Column(
      children: [
        // Instructions text
        Padding(
          padding: EdgeInsets.symmetric(horizontal: size.width * 0.03),
          child: Text(
            'Select the plants you want to include in your service:',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit',
              color: AppColors.gray,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: size.height * 0.02),
        // Plant list that takes remaining space
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: size.width * 0.03),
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
    );
  }
}
