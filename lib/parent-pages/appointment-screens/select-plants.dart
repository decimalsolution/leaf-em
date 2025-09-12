import 'dart:developer' as developer;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/add-new-plant.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-equipment.dart';
import 'package:leaf_em/plant-models/plant.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/widgets/appointment_header.dart';
import 'package:leaf_em/services/plant_service.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/utils/service-selection-state.dart';

class SelectPlants extends StatefulWidget {
  const SelectPlants({super.key});

  @override
  State<SelectPlants> createState() => _SelectPlantsState();
}

class _SelectPlantsState extends State<SelectPlants> {
  final PlantService _plantService = PlantService();
  List<Plant> plants = [];
  final ServiceSelectionState _selectionState = ServiceSelectionState();
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchPlants();
  }

  Future<void> _fetchPlants() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _plantService.fetchPlants();
    if (result['success'] == true && mounted) {
      setState(() {
        plants = List<Plant>.from(result['data']);
        _isLoading = false;
      });

      // Sync selected plants with the current plant list
      _syncSelectedPlants();
    } else if (mounted) {
      setState(() {
        _isLoading = false;
        _errorMessage = result['message'] ?? 'Failed to load plants';
      });
      developer.log('Failed to fetch plants: ${result['message']}');
    }
  }

  void _syncSelectedPlants() {
    // Remove any selected plants that no longer exist in the current plant list
    _selectionState.selectedPlants.removeWhere((selectedPlant) {
      return !plants.any((plant) => plant.id == selectedPlant.id);
    });
  }

  void _togglePlantSelection(Plant plant) {
    setState(() {
      _selectionState.togglePlantSelection(plant);
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header Section
            Container(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: size.width * 0.04),
                child: AppointmentHeader(
                  title: 'SELECT PLANTS',
                  currentStep: 4,
                  totalSteps: 6,
                  screenHeight: size.height,
                  icon: Icons.local_florist,
                  onBackPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ),

            // Content Section
            Expanded(
              child:
                  _isLoading
                      ? _buildLoadingState()
                      : _errorMessage != null
                      ? _buildErrorState()
                      : plants.isEmpty
                      ? _buildEmptyState(size)
                      : _buildPlantList(size),
            ),

            // Bottom Section with Selected Count and Continue Button
            Container(
              color: Colors.white,
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    size.width * 0.04,
                    size.width * 0.02,
                    size.width * 0.04,
                    size.width * 0.04,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_selectionState.selectedPlants.isNotEmpty)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: size.width * 0.03,
                            vertical: size.height * 0.008,
                          ),
                          margin: EdgeInsets.only(bottom: size.height * 0.01),
                          decoration: BoxDecoration(
                            color: AppColors.lightGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.lightGreen,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: AppColors.mediumGreen,
                                size: 16,
                              ),
                              SizedBox(width: size.width * 0.015),
                              Text(
                                '${_selectionState.selectedPlants.length} plant${_selectionState.selectedPlants.length != 1 ? 's' : ''} selected',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontFamily: 'Outfit-Medium',
                                  color: AppColors.mediumGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      CustomButton(
                        text:
                            _selectionState.selectedPlants.isNotEmpty
                                ? 'CONTINUE'
                                : 'SKIP',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (context) => const AppointmentEquipment(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.mediumGreen),
          ),
          SizedBox(height: 16),
          Text(
            'Loading your plants...',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-Medium',
              color: AppColors.gray,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.red.shade400,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Unable to load plants',
              style: TextStyle(
                fontSize: 20,
                fontFamily: 'Outfit-SemiBold',
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage ??
                  'Something went wrong while fetching your plants',
              style: const TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit',
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _fetchPlants,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryButton,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(Size size) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(size.width * 0.08),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(size.width * 0.08),
              decoration: BoxDecoration(
                color: AppColors.lightGreen.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.eco,
                size: size.width * 0.2,
                color: AppColors.mediumGreen,
              ),
            ),
            SizedBox(height: size.height * 0.03),
            Text(
              'No plants yet!',
              style: TextStyle(
                fontSize: 24,
                fontFamily: 'Unbounded-Bold',
                color: AppColors.mediumGreen,
              ),
            ),
            SizedBox(height: size.height * 0.015),
            Text(
              'You haven\'t added any plants to your profile yet. You can still continue with your appointment booking.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit',
                color: AppColors.gray,
                height: 1.4,
              ),
            ),
            SizedBox(height: size.height * 0.03),
            OutlinedButton.icon(
              onPressed: () async {
                // Navigate to add plant screen and await result
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddNewPlant()),
                );

                // If a plant was successfully added, refresh the plant list
                if (result == true) {
                  _fetchPlants();
                }
              },
              icon: Icon(Icons.add, color: AppColors.mediumGreen),
              label: Text(
                'Add Your First Plant',
                style: TextStyle(
                  fontFamily: 'Outfit-Medium',
                  color: AppColors.mediumGreen,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.mediumGreen),
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlantList(Size size) {
    return Column(
      children: [
        // Instructions Section
        Container(
          width: double.infinity,
          margin: EdgeInsets.fromLTRB(
            size.width * 0.04,
            size.width * 0.02,
            size.width * 0.04,
            size.width * 0.02,
          ),
          padding: EdgeInsets.all(size.width * 0.03),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppColors.mediumGreen,
                        size: 18,
                      ),
                      SizedBox(width: size.width * 0.015),
                      Text(
                        'Select Plants',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Outfit-SemiBold',
                          color: AppColors.mediumGreen,
                        ),
                      ),
                    ],
                  ),
                  // Add Plant button
                  TextButton.icon(
                    onPressed: () async {
                      // Navigate to add plant screen and await result
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddNewPlant(),
                        ),
                      );

                      // If a plant was successfully added, refresh the plant list
                      if (result == true) {
                        _fetchPlants();
                      }
                    },
                    icon: Icon(
                      Icons.add,
                      color: AppColors.mediumGreen,
                      size: 16,
                    ),
                    label: Text(
                      'Add Plant',
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Outfit-Medium',
                        color: AppColors.mediumGreen,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ],
              ),
              SizedBox(height: size.height * 0.005),
              Text(
                'Choose the plants you want to include in your appointment. You can select multiple plants or skip this step.',
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Outfit',
                  color: AppColors.gray,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),

        // Plant Grid
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: size.width * 0.04),
            child: GridView.builder(
              padding: EdgeInsets.only(
                top: size.height * 0.01,
                bottom: size.height * 0.01,
              ),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: size.width > 600 ? 3 : 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: size.width * 0.025,
                mainAxisSpacing: size.width * 0.025,
              ),
              itemCount: plants.length,
              itemBuilder: (context, index) {
                final plant = plants[index];
                final bool isSelected = _selectionState.isPlantSelected(plant);

                String plantImageURL =
                    plant.imagePath != null && plant.imagePath!.isNotEmpty
                        ? apiBaseUrl.replaceAll('/api', '') + plant.imagePath!
                        : '';

                return GestureDetector(
                  onTap: () => _togglePlantSelection(plant),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            isSelected
                                ? AppColors.mediumGreen
                                : Colors.transparent,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              isSelected
                                  ? AppColors.mediumGreen.withOpacity(0.2)
                                  : Colors.black.withOpacity(0.08),
                          blurRadius: isSelected ? 8 : 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Plant Image Container
                        Expanded(
                          flex: 4,
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(10),
                              ),
                              color: AppColors.cream,
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(10),
                              ),
                              child: Stack(
                                children: [
                                  if (plantImageURL.isNotEmpty)
                                    Image.network(
                                      plantImageURL,
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (
                                        context,
                                        error,
                                        stackTrace,
                                      ) {
                                        return _buildPlantPlaceholder();
                                      },
                                    )
                                  else
                                    _buildPlantPlaceholder(),

                                  // Selection Indicator
                                  Positioned(
                                    top: 6,
                                    right: 6,
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      width: 20,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        color:
                                            isSelected
                                                ? AppColors.mediumGreen
                                                : Colors.white.withOpacity(0.8),
                                        shape: BoxShape.circle,
                                        border:
                                            isSelected
                                                ? null
                                                : Border.all(
                                                  color: Colors.grey.shade300,
                                                ),
                                      ),
                                      child:
                                          isSelected
                                              ? Icon(
                                                Icons.check,
                                                size: 12,
                                                color: Colors.white,
                                              )
                                              : null,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // Plant Info
                        Expanded(
                          flex: 3,
                          child: Padding(
                            padding: EdgeInsets.all(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  plant.name,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontFamily: 'Outfit-SemiBold',
                                    color: AppColors.darkGreen,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 2),
                                if (plant.location != null &&
                                    plant.location!.isNotEmpty)
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.location_on,
                                        size: 10,
                                        color: AppColors.gray,
                                      ),
                                      SizedBox(width: 2),
                                      Expanded(
                                        child: Text(
                                          plant.location!,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontFamily: 'Outfit',
                                            color: AppColors.gray,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                Spacer(),
                                if (plant.category != null &&
                                    plant.category!.isNotEmpty)
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.lightGreen.withOpacity(
                                        0.2,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      plant.category!,
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontFamily: 'Outfit-Medium',
                                        color: AppColors.mediumGreen,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlantPlaceholder() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppColors.lightGreen.withOpacity(0.1),
      child: Icon(
        Icons.eco,
        size: 32,
        color: AppColors.mediumGreen.withOpacity(0.5),
      ),
    );
  }
}
