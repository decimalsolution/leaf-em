import 'package:flutter/material.dart';
import 'package:leaf_em/services/appointment_service.dart';
import 'package:leaf_em/services/plant_service.dart';
import 'package:leaf_em/services/service_location_service.dart';
import 'package:leaf_em/services/users_service.dart';
import 'package:leaf_em/services/chemical_equipment_service.dart';
import 'package:leaf_em/utils/service-selection-state.dart';
import 'package:leaf_em/plant-models/plant.dart';

class BookAgainService {
  final AppointmentService _appointmentService = AppointmentService();
  final PlantService _plantService = PlantService();
  final ServiceLocationService _serviceLocationService =
      ServiceLocationService();
  final UsersService _usersService = UsersService();
  final ChemicalEquipmentService _equipmentService = ChemicalEquipmentService();

  /// Fetches appointment data by ID and populates ServiceSelectionState
  /// Validates that all preselected data is still available
  /// Returns success/failure result and message with details of any removed items
  Future<Map<String, dynamic>> bookAgainFromAppointmentId(
    String appointmentId, {
    required String userType,
  }) async {
    try {
      // Fetch the appointment data
      final appointmentResult = await _appointmentService.fetchAppointmentById(
        appointmentId,
        userType: userType,
      );

      if (appointmentResult['success'] != true) {
        return {
          'success': false,
          'message':
              appointmentResult['message'] ?? 'Failed to fetch appointment',
        };
      }

      final appointmentData = appointmentResult['data'];
      if (appointmentData == null) {
        return {'success': false, 'message': 'No appointment data found'};
      }

      // Clear existing state
      ServiceSelectionState().clearSelections();

      // Validate and map appointment data to ServiceSelectionState
      final validationResult = await _validateAndMapAppointmentData(
        appointmentData,
      );

      return validationResult;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error loading appointment data: ${e.toString()}',
      };
    }
  }

  /// Validates and maps the appointment data to ServiceSelectionState
  /// Returns result with details of any removed items
  Future<Map<String, dynamic>> _validateAndMapAppointmentData(
    Map<String, dynamic> appointmentData,
  ) async {
    final state = ServiceSelectionState();
    List<String> removedItems = [];
    List<String> warnings = [];

    // Step 1: Validate sitter availability and set sitter ID
    final sitterValidation = await _validateSitter(appointmentData);
    if (!sitterValidation['isValid']) {
      return {'success': false, 'message': sitterValidation['message']};
    }
    state.sitterId = sitterValidation['sitterId'];

    // Step 2: Set location/address (this usually doesn't change)
    if (appointmentData['address'] != null) {
      state.selectedLocation = appointmentData['address'];
    }

    // Step 3: Set timing information (but don't set specific date as user needs to select new date)
    _setTimingInformation(appointmentData, state);

    // Step 4: Set recurring information
    if (appointmentData['isRecurring'] != null) {
      state.isRecurring = appointmentData['isRecurring'] as bool? ?? false;
    }

    // Step 5: Validate and map services
    final serviceValidation = await _validateAndMapServices(
      appointmentData,
      state,
    );
    removedItems.addAll(serviceValidation['removedItems']);
    warnings.addAll(serviceValidation['warnings']);

    // Step 6: Validate and set equipment
    final equipmentValidation = await _validateAndMapEquipment(
      appointmentData,
      state,
    );
    removedItems.addAll(equipmentValidation['removedItems']);

    // Step 7: Validate and set plants
    final plantValidation = await _validateAndMapPlants(appointmentData, state);
    removedItems.addAll(plantValidation['removedItems']);

    // Log final state summary for debugging
    print('\n🎯 BookAgain Service - Final State Summary:');
    print('📍 Sitter ID: ${state.sitterId}');
    print('🏠 Address: ${state.selectedLocation?.name}');
    print('🪴 Selected Plants: ${state.selectedPlants.length}');
    print('⏰ Time: ${state.startTime} - ${state.endTime}');
    print('\n📋 Services Summary:');
    print(
      '   Potted Option: ${state.selectedPottedOption != null ? 'Selected' : 'None'}',
    );
    print(
      '   Indoor Additional: ${state.indoorPottedAdditionalServices.length} services',
    );
    print(
      '   Outdoor Additional: ${state.outdoorPottedAdditionalServices.length} services',
    );
    print(
      '   Bed/Garden Option: ${state.bedGardenOption != null ? 'Selected' : 'None'}',
    );
    print(
      '   Garden Additional: ${state.outdoorGardenAdditionalServices.length} services',
    );
    print(
      '   Bed Additional: ${state.outdoorBedAdditionalServices.length} services',
    );
    print('\n🛠️ Equipment: ${state.chemicalEquipment.length} items');
    print(
      '💰 Costs: Potted(\$${state.totalPottedCost}), Bed/Garden(\$${state.totalBedGardenCost})',
    );
    print('❌ Removed Items: ${removedItems.join(', ')}');
    print('⚠️ Warnings: ${warnings.join(', ')}\n');

    // Prepare response message
    String message = 'Appointment data loaded successfully';
    if (removedItems.isNotEmpty || warnings.isNotEmpty) {
      List<String> messageDetails = [];
      if (removedItems.isNotEmpty) {
        messageDetails.add(
          'Some items were removed as they\'re no longer available: ${removedItems.join(', ')}',
        );
      }
      if (warnings.isNotEmpty) {
        messageDetails.add('Warnings: ${warnings.join(', ')}');
      }
      message += '\n\n${messageDetails.join('\n')}';
    }

    return {
      'success': true,
      'message': message,
      'removedItems': removedItems,
      'warnings': warnings,
    };
  }

  /// Validates if the sitter is still active and available
  Future<Map<String, dynamic>> _validateSitter(
    Map<String, dynamic> appointmentData,
  ) async {
    if (appointmentData['plantSitter'] == null ||
        appointmentData['plantSitter']['id'] == null) {
      return {
        'isValid': false,
        'message': 'No sitter information found in appointment',
      };
    }

    final sitterId = appointmentData['plantSitter']['id'].toString();

    try {
      final sitterResult = await _usersService.fetchSitterById(sitterId);
      if (sitterResult['success'] != true) {
        return {'isValid': false, 'message': 'Sitter is no longer available'};
      }

      final sitterData = sitterResult['data'];
      if (sitterData['status'] != 'approved' ||
          sitterData['is_active'] != true) {
        return {
          'isValid': false,
          'message': 'Sitter is no longer active or approved',
        };
      }

      return {'isValid': true, 'sitterId': sitterId};
    } catch (e) {
      return {
        'isValid': false,
        'message': 'Could not verify sitter availability',
      };
    }
  }

  /// Sets timing information from appointment data
  void _setTimingInformation(
    Map<String, dynamic> appointmentData,
    ServiceSelectionState state,
  ) {
    if (appointmentData['schedule'] != null) {
      final schedule = appointmentData['schedule'];
      if (schedule['startDate'] != null && schedule['endDate'] != null) {
        try {
          final startDateTime = DateTime.parse(schedule['startDate']);
          final endDateTime = DateTime.parse(schedule['endDate']);

          state.startTime = TimeOfDay(
            hour: startDateTime.hour,
            minute: startDateTime.minute,
          );
          state.endTime = TimeOfDay(
            hour: endDateTime.hour,
            minute: endDateTime.minute,
          );
        } catch (e) {
          // If parsing fails, keep default times
          print('Error parsing schedule times: $e');
        }
      }
    }
  }

  /// Validates and maps services from appointment to ServiceSelectionState
  Future<Map<String, dynamic>> _validateAndMapServices(
    Map<String, dynamic> appointmentData,
    ServiceSelectionState state,
  ) async {
    List<String> removedItems = [];
    List<String> warnings = [];

    if (appointmentData['services'] == null ||
        !(appointmentData['services'] is List)) {
      return {'removedItems': removedItems, 'warnings': warnings};
    }

    // Debug: Log all services from original appointment
    print(
      '\n🔍 BookAgain: Processing ${appointmentData['services'].length} services from appointment:',
    );
    for (int i = 0; i < appointmentData['services'].length; i++) {
      final service = appointmentData['services'][i];
      final constantDetail = service['constantDetail'];
      print('   ${i + 1}. ${service['label']} (${service['serviceId']})');
      print(
        '      Category: ${constantDetail?['name']} - ${constantDetail?['value']}',
      );
      print(
        '      Quantity: ${service['quantity']}, Value: ${service['value']}, Total: ${service['total']}',
      );
    }
    print('');

    try {
      // Fetch current sitter services
      final sitterServicesResult = await _serviceLocationService
          .fetchGroupedServiceLocationsForSitter(state.sitterId);
      if (sitterServicesResult['success'] != true) {
        warnings.add('Could not verify service availability');
        return {'removedItems': removedItems, 'warnings': warnings};
      }

      final currentSitterServices =
          sitterServicesResult['data'] as List<dynamic>;

      // Create a map of available services grouped by service ID
      Map<String, dynamic> serviceIdToLocations = {};

      for (var serviceGroup in currentSitterServices) {
        if (serviceGroup['locations'] != null) {
          for (var location in serviceGroup['locations']) {
            if (location['service'] != null &&
                location['service']['_id'] != null) {
              final serviceId = location['service']['_id'];

              // Group locations by service ID
              if (!serviceIdToLocations.containsKey(serviceId)) {
                serviceIdToLocations[serviceId] = [];
              }
              serviceIdToLocations[serviceId].add(location);
            }
          }
        }
      }

      // Validate and map each service from the original appointment
      for (var service in appointmentData['services']) {
        if (service == null || service['serviceId'] == null) continue;

        final serviceId = service['serviceId'].toString();
        final constantDetail = service['constantDetail'];

        // Find the matching location based on service ID and category
        dynamic matchingLocation;

        if (serviceIdToLocations.containsKey(serviceId)) {
          final possibleLocations =
              serviceIdToLocations[serviceId] as List<dynamic>;

          // If there's only one location for this service, use it
          if (possibleLocations.length == 1) {
            matchingLocation = possibleLocations.first;
          } else if (constantDetail != null && constantDetail['name'] != null) {
            // Multiple locations - find the one that matches the category
            final categoryName = constantDetail['name'].toString();

            // Create a mapping from constant IDs to category names for sitter services
            Map<String, String> constantIdToCategory = {};
            for (var serviceGroup in currentSitterServices) {
              final groupId = serviceGroup['_id']?.toString() ?? '';
              if (groupId.isNotEmpty) {
                // Extract locations to get constant_id mapping
                if (serviceGroup['locations'] != null) {
                  for (var location in serviceGroup['locations']) {
                    final constantId = location['constant_id']?.toString();
                    if (constantId != null) {
                      constantIdToCategory[constantId] = groupId;
                    }
                  }
                }
              }
            }

            // Find location with matching category
            print(
              '🔍 BookAgain: Matching service "${service['label']}" (${serviceId})',
            );
            print('   Target category: $categoryName');
            print('   Available locations: ${possibleLocations.length}');

            for (var location in possibleLocations) {
              final locationConstantId = location['constant_id']?.toString();
              if (locationConstantId != null) {
                final locationCategory =
                    constantIdToCategory[locationConstantId];
                print(
                  '     Location constant_id: $locationConstantId -> category: $locationCategory',
                );
                if (locationCategory == categoryName) {
                  matchingLocation = location;
                  print('     ✅ Found matching category!');
                  break;
                }
              }
            }

            // If no exact category match, use the first available location as fallback
            if (matchingLocation == null) {
              matchingLocation = possibleLocations.first;
            }
          } else {
            // No category info, use first available
            matchingLocation = possibleLocations.first;
          }
        }

        // Check if this service is still available
        if (matchingLocation == null) {
          removedItems.add(service['label'] ?? 'Unknown service');
          continue;
        }

        // Map the service if it's still available
        if (constantDetail != null) {
          final serviceType =
              constantDetail['name']; // "plant" or "square-feet"
          final serviceValue =
              constantDetail['value']; // "indoor watering", "outdoor watering", etc.

          if (serviceType == 'plant') {
            // This is a potted plant service (main watering)
            print(
              '🌱 BookAgain: Mapping potted service: ${service['label']} (category: $serviceValue)',
            );
            await _mapPottedService(
              service,
              serviceValue,
              state,
              matchingLocation,
            );
          } else if (serviceType == 'square-feet') {
            // This is a bed/garden service (main watering)
            print(
              '🏡 BookAgain: Mapping bed/garden service: ${service['label']} (category: $serviceValue)',
            );
            await _mapBedGardenService(
              service,
              serviceValue,
              state,
              matchingLocation,
            );
          } else if (serviceType == 'indoor-potted' ||
              serviceType == 'outdoor-potted') {
            // This is an additional potted plant service
            print(
              '🌱 BookAgain: Mapping additional potted service: ${service['label']} (category: $serviceValue)',
            );
            await _mapPottedService(
              service,
              serviceValue,
              state,
              matchingLocation,
            );
          } else if (serviceType == 'outdoor-beds' ||
              serviceType == 'outdoor-garden') {
            // This is an additional bed/garden service
            print(
              '🏡 BookAgain: Mapping additional bed/garden service: ${service['label']} (category: $serviceValue)',
            );
            await _mapBedGardenService(
              service,
              serviceValue,
              state,
              matchingLocation,
            );
          } else {
            print(
              '⚠️ BookAgain: Unknown service type "$serviceType" for service: ${service['label']}',
            );
          }
        }
      }

      // Update combined services
      state.updateCombinedPottedServices();
      state.updateCombinedBedGardenServices();
    } catch (e) {
      warnings.add('Error validating services: ${e.toString()}');
    }

    return {'removedItems': removedItems, 'warnings': warnings};
  }

  /// Maps a potted plant service to the appropriate state with current pricing
  Future<void> _mapPottedService(
    Map<String, dynamic> service,
    String serviceValue,
    ServiceSelectionState state,
    dynamic currentServiceData,
  ) async {
    final serviceData = {
      'service': {'_id': service['serviceId'], 'name': service['label']},
      'rate':
          currentServiceData['rate'] ?? service['value'], // Use current rate
      'quantity': service['quantity'] ?? 1,
      'total':
          (currentServiceData['rate'] ?? service['value']) *
          (service['quantity'] ?? 1),
    };

    // Check the constantDetail name to determine service category
    final constantDetailName =
        service['constantDetail']?['name']?.toString().toLowerCase() ?? '';

    print('🔍 _mapPottedService: Service: ${service['label']}');
    print('   serviceValue: "$serviceValue"');
    print('   constantDetailName: "$constantDetailName"');

    // Determine if it's a watering service or additional service
    if (serviceValue.contains('watering')) {
      // This is the main watering service
      state.selectedPottedOption = serviceData;
      state.pottedWateringCost =
          (serviceData['total'] as num?)?.toDouble() ?? 0.0;
    } else if (constantDetailName == 'indoor-potted' ||
        serviceValue.contains('indoor potted')) {
      // This is an indoor potted additional service
      state.indoorPottedAdditionalServices.add(serviceData);
      state.indoorPottedAdditionalServicesPlantCount +=
          (service['quantity'] as num?)?.toInt() ?? 0;
      state.indoorPottedAdditionalServicesCost +=
          (serviceData['total'] as num?)?.toDouble() ?? 0.0;
      print(
        '✅ BookAgain: Added indoor potted service: ${serviceData['service']['name']} (${serviceData['total']})',
      );
    } else if (constantDetailName == 'outdoor-potted' ||
        serviceValue.contains('outdoor potted')) {
      // This is an outdoor potted additional service
      state.outdoorPottedAdditionalServices.add(serviceData);
      state.outdoorPottedAdditionalServicesPlantCount +=
          (service['quantity'] as num?)?.toInt() ?? 0;
      state.outdoorPottedAdditionalServicesCost +=
          (serviceData['total'] as num?)?.toDouble() ?? 0.0;
      print(
        '✅ BookAgain: Added outdoor potted service: ${serviceData['service']['name']} (${serviceData['total']})',
      );
    }

    // Update total potted cost
    state.totalPottedCost =
        state.pottedWateringCost +
        state.indoorPottedAdditionalServicesCost +
        state.outdoorPottedAdditionalServicesCost;
  }

  /// Maps a bed/garden service to the appropriate state with current pricing
  Future<void> _mapBedGardenService(
    Map<String, dynamic> service,
    String serviceValue,
    ServiceSelectionState state,
    dynamic currentServiceData,
  ) async {
    final serviceData = {
      'service': {'_id': service['serviceId'], 'name': service['label']},
      'rate':
          currentServiceData['rate'] ?? service['value'], // Use current rate
      'quantity': service['quantity'] ?? 1,
      'total':
          (currentServiceData['rate'] ?? service['value']) *
          (service['quantity'] ?? 1),
    };

    // Check the constantDetail name to determine service category
    final constantDetailName =
        service['constantDetail']?['name']?.toString().toLowerCase() ?? '';

    print('🔍 _mapBedGardenService: Service: ${service['label']}');
    print('   serviceValue: "$serviceValue"');
    print('   constantDetailName: "$constantDetailName"');

    // Determine if it's a watering service or additional service
    if (serviceValue.contains('watering')) {
      // This is the main watering service
      state.bedGardenOption = serviceData;
      state.bedGardenWateringCost =
          (serviceData['total'] as num?)?.toDouble() ?? 0.0;
    } else if (constantDetailName == 'outdoor-garden' ||
        serviceValue.contains('outdoor garden')) {
      // This is an outdoor garden additional service
      state.outdoorGardenAdditionalServices.add(serviceData);
      state.outdoorGardenAdditionalServicesArea +=
          (service['quantity'] as num?)?.toDouble() ?? 0.0;
      state.outdoorGardenAdditionalServicesCost +=
          (serviceData['total'] as num?)?.toDouble() ?? 0.0;
      print(
        '✅ BookAgain: Added outdoor garden service: ${serviceData['service']['name']} (${serviceData['total']})',
      );
    } else if (constantDetailName == 'outdoor-beds' ||
        serviceValue.contains('outdoor beds')) {
      // This is an outdoor bed additional service
      state.outdoorBedAdditionalServices.add(serviceData);
      state.outdoorBedAdditionalServicesArea +=
          (service['quantity'] as num?)?.toDouble() ?? 0.0;
      state.outdoorBedAdditionalServicesCost +=
          (serviceData['total'] as num?)?.toDouble() ?? 0.0;
      print(
        '✅ BookAgain: Added outdoor bed service: ${serviceData['service']['name']} (${serviceData['total']})',
      );
    }

    // Update total bed garden cost
    state.totalBedGardenCost =
        state.bedGardenWateringCost +
        state.outdoorGardenAdditionalServicesCost +
        state.outdoorBedAdditionalServicesCost;
  }

  /// Validates and maps equipment from appointment to ServiceSelectionState
  Future<Map<String, dynamic>> _validateAndMapEquipment(
    Map<String, dynamic> appointmentData,
    ServiceSelectionState state,
  ) async {
    List<String> removedItems = [];

    try {
      // Fetch current available equipment
      final equipmentResult = await _equipmentService.fetchChemicalEquipments();
      if (equipmentResult['success'] != true) {
        // If we can't fetch current equipment, skip validation but warn user
        return {
          'removedItems': [],
          'warnings': ['Could not verify equipment availability'],
        };
      }

      final currentEquipment = equipmentResult['data'] as List<dynamic>;
      final availableEquipmentIds =
          currentEquipment.map((e) => e['_id'].toString()).toSet();

      // Validate predefined equipment
      if (appointmentData['equipments'] != null &&
          appointmentData['equipments'] is List) {
        List<Map<String, dynamic>> validEquipment = [];

        for (var equipment in appointmentData['equipments']) {
          if (equipment != null) {
            // Check both _id and chemical_equipment_id fields
            final equipmentId =
                equipment['chemical_equipment_id']?.toString() ??
                equipment['_id']?.toString();
            if (equipmentId != null &&
                availableEquipmentIds.contains(equipmentId)) {
              // Create standardized equipment object for ServiceSelectionState
              validEquipment.add({
                '_id': equipmentId,
                'name':
                    equipment['label'] ??
                    equipment['name'] ??
                    'Unknown equipment',
                'label':
                    equipment['label'] ??
                    equipment['name'] ??
                    'Unknown equipment',
              });
            } else {
              removedItems.add(
                equipment['label'] ?? equipment['name'] ?? 'Unknown equipment',
              );
            }
          }
        }

        state.chemicalEquipment = validEquipment;
      }

      // Set custom equipment (these don't need validation as they're user-defined)
      if (appointmentData['customChemicalEquipment'] != null &&
          appointmentData['customChemicalEquipment'] is List) {
        state.customChemicalEquipment = List<String>.from(
          appointmentData['customChemicalEquipment'],
        );
      }
    } catch (e) {
      print('Error validating equipment: $e');
    }

    return {'removedItems': removedItems};
  }

  /// Validates and maps plants from appointment to ServiceSelectionState
  Future<Map<String, dynamic>> _validateAndMapPlants(
    Map<String, dynamic> appointmentData,
    ServiceSelectionState state,
  ) async {
    List<String> removedItems = [];

    if (appointmentData['appointmentSlotPlants'] == null ||
        !(appointmentData['appointmentSlotPlants'] is List)) {
      return {'removedItems': removedItems};
    }

    try {
      // Fetch current user plants
      final plantsResult = await _plantService.fetchPlants();
      if (plantsResult['success'] != true) {
        return {
          'removedItems': [],
          'warnings': ['Could not verify plant availability'],
        };
      }

      final currentPlants = plantsResult['data'] as List<Plant>;
      final availablePlantIds = currentPlants.map((p) => p.id).toSet();

      List<Plant> validPlants = [];

      for (var appointmentPlant in appointmentData['appointmentSlotPlants']) {
        if (appointmentPlant == null) continue;

        // Try to get plant ID - could be in different fields
        String? plantId;
        if (appointmentPlant['plantId'] != null) {
          plantId = appointmentPlant['plantId'].toString();
        } else if (appointmentPlant['plant_id'] != null) {
          plantId = appointmentPlant['plant_id'].toString();
        } else if (appointmentPlant['id'] != null) {
          plantId = appointmentPlant['id'].toString();
        }

        if (plantId != null) {
          // Check if plant still exists in user's account
          if (availablePlantIds.contains(plantId)) {
            // Find the plant object
            final plant = currentPlants.firstWhere((p) => p.id == plantId);
            validPlants.add(plant);
          } else {
            // Plant no longer exists
            final plantName =
                appointmentPlant['plant']?['name'] ??
                appointmentPlant['name'] ??
                'Unknown plant';
            removedItems.add(plantName);
          }
        }
      }

      state.selectedPlants = validPlants;
    } catch (e) {
      print('Error validating plants: $e');
    }

    return {'removedItems': removedItems};
  }
}
