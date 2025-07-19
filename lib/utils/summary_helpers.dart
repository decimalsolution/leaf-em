import 'package:flutter/material.dart';
import 'package:leaf_em/utils/service-selection-state.dart';

class SummaryHelpers {
  /// Converts DateTime and TimeOfDay to ISO8601 string with timezone offset
  static String toIso8601WithOffset(DateTime dateTime) {
    final offset = dateTime.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final hours = offset.inHours.abs().toString().padLeft(2, '0');
    final minutes = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
    return '${dateTime.toIso8601String()}$sign$hours:$minutes';
  }

  /// Builds appointment data for API submission
  static Map<String, dynamic> buildAppointmentData(
    ServiceSelectionState state,
  ) {
    // Helper to combine date and time
    DateTime combineDateAndTime(DateTime date, TimeOfDay time) {
      return DateTime(date.year, date.month, date.day, time.hour, time.minute);
    }

    final DateTime baseDate = state.selectedDate;
    final DateTime startDateTime = combineDateAndTime(
      baseDate,
      state.startTime,
    );
    final DateTime endDateTime = combineDateAndTime(baseDate, state.endTime);

    return {
      // Potted services
      'potted_option': state.selectedPottedOption,
      'indoor_potted_additional_services': state.indoorPottedAdditionalServices,
      'indoor_potted_plant_count':
          state.indoorPottedAdditionalServicesPlantCount,
      'indoor_potted_additional_cost': state.indoorPottedAdditionalServicesCost,
      'outdoor_potted_additional_services':
          state.outdoorPottedAdditionalServices,
      'outdoor_potted_plant_count':
          state.outdoorPottedAdditionalServicesPlantCount,
      'outdoor_potted_additional_cost':
          state.outdoorPottedAdditionalServicesCost,
      'potted_cost': state.totalPottedCost,

      // Bed garden services
      'bed_garden_option': state.bedGardenOption,
      'outdoor_garden_additional_services':
          state.outdoorGardenAdditionalServices,
      'outdoor_garden_area': state.outdoorGardenAdditionalServicesArea,
      'outdoor_garden_additional_cost':
          state.outdoorGardenAdditionalServicesCost,
      'outdoor_bed_additional_services': state.outdoorBedAdditionalServices,
      'outdoor_bed_area': state.outdoorBedAdditionalServicesArea,
      'outdoor_bed_additional_cost': state.outdoorBedAdditionalServicesCost,
      'bed_garden_cost': state.totalBedGardenCost,

      // Equipment and pricing
      'chemical_equipment': state.chemicalEquipment,
      'custom_chemical_equipment': state.customChemicalEquipment,
      'subtotal': state.totalPottedCost + state.totalBedGardenCost,
      'platform_fee':
          ((state.totalPottedCost + state.totalBedGardenCost) * 0.10),
      'total': (state.totalPottedCost + state.totalBedGardenCost) * 1.10,

      // Location and scheduling
      'location': state.selectedLocation,
      'start_date': toIso8601WithOffset(startDateTime),
      'end_date': toIso8601WithOffset(endDateTime),
      'start_time':
          '${state.startTime.hour == 0 ? '00' : state.startTime.hour}:${state.startTime.minute == 0 ? '00' : state.startTime.minute} ${state.startTime.period.name}',
      'end_time':
          '${state.endTime.hour == 0 ? '00' : state.endTime.hour}:${state.endTime.minute == 0 ? '00' : state.endTime.minute} ${state.endTime.period.name}',
      'is_recurring': state.isRecurring,
      'recurrence_pattern': state.recurrencePattern,
      'end_condition': state.endCondition,
      'selected_weekly_days': state.selectedWeeklyDays,
      'selected_twice_weekly_days': state.selectedTwiceWeeklyDays,
      'monthly_date': state.monthlyDate,
      'selected_end_date':
          state.selectedEndDate != null
              ? toIso8601WithOffset(state.selectedEndDate!)
              : null,
      'occurrence_count': state.occurrenceCount,
      'sitter_id': state.sitterId,

      // Selected plants
      'selected_plants':
          state.selectedPlants.map((plant) => plant.toJson()).toList(),
      'plant_count': state.selectedPlants.length,
    };
  }

  /// Calculates pricing information
  static Map<String, double> calculatePricing(ServiceSelectionState state) {
    final double subtotal = state.totalPottedCost + state.totalBedGardenCost;
    final double platformFee = double.parse(
      (subtotal * 0.10).toStringAsFixed(2),
    );
    final double total = subtotal + platformFee;

    return {'subtotal': subtotal, 'platformFee': platformFee, 'total': total};
  }

  /// Checks if services section should be visible
  static bool shouldShowServicesSection(ServiceSelectionState state) {
    return state.selectedPottedOption != null ||
        state.indoorPottedAdditionalServices.isNotEmpty ||
        state.outdoorPottedAdditionalServices.isNotEmpty ||
        state.bedGardenOption != null ||
        state.outdoorGardenAdditionalServices.isNotEmpty ||
        state.outdoorBedAdditionalServices.isNotEmpty;
  }

  /// Checks if plants section should be visible
  static bool shouldShowPlantsSection(ServiceSelectionState state) {
    return state.selectedPlants.isNotEmpty;
  }

  /// Checks if equipment section should be visible
  static bool shouldShowEquipmentSection(ServiceSelectionState state) {
    return state.chemicalEquipment.isNotEmpty ||
        state.customChemicalEquipment.isNotEmpty;
  }
}
