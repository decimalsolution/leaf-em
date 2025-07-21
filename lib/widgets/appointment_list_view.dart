import 'dart:developer';

import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';
import 'package:flutter/material.dart';
import 'package:leaf_em/utils/appointment_status_utils.dart';
import 'package:leaf_em/widgets/appointment_card_widget.dart';
import 'package:leaf_em/widgets/grouped_recurring_card.dart';

import 'appointment_list_models.dart';
import 'package:leaf_em/sitter-pages/appointment-overview.dart';

class AppointmentListView extends StatelessWidget {
  final List<Map<String, dynamic>> displayAppointments;
  final List<CustomPopupMenuController> controllers;
  final AppointmentTabConfig? tabConfig;
  final int? tabIndex;
  final AppointmentListConfig parentConfig;
  final bool groupRecurringAppointments;
  final AnimationController buttonAnimationController;
  final Animation<double> buttonAnimation;
  final Future<void> Function() onRefresh;

  const AppointmentListView({
    Key? key,
    required this.displayAppointments,
    required this.controllers,
    required this.tabConfig,
    this.tabIndex,
    required this.parentConfig,
    required this.groupRecurringAppointments,
    required this.buttonAnimationController,
    required this.buttonAnimation,
    required this.onRefresh,
  }) : super(key: key);

  Map<String, List<Map<String, dynamic>>> _groupAppointmentsByRecurringId(
    List<Map<String, dynamic>> appointments,
  ) {
    final Map<String, List<Map<String, dynamic>>> grouped = {};
    final List<Map<String, dynamic>> nonRecurring = [];

    for (final appointment in appointments) {
      final isRecurring = appointment['is_recurring'] == true;
      final recurringGroupId = appointment['recurring_group_id']?.toString();

      if (isRecurring &&
          recurringGroupId != null &&
          recurringGroupId.isNotEmpty) {
        grouped.putIfAbsent(recurringGroupId, () => []);
        grouped[recurringGroupId]!.add(appointment);
      } else {
        nonRecurring.add(appointment);
      }
    }

    // Add non-recurring appointments as individual groups
    for (final appointment in nonRecurring) {
      final uniqueKey = 'single_${appointment['_id']}';
      grouped[uniqueKey] = [appointment];
    }

    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    if (groupRecurringAppointments) {
      final groupedAppointments = _groupAppointmentsByRecurringId(
        displayAppointments,
      );
      final groupEntries = groupedAppointments.entries.toList();

      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.03,
            vertical: screenHeight * 0.01,
          ),
          itemCount: groupEntries.length,
          itemBuilder: (context, index) {
            final entry = groupEntries[index];
            final appointmentGroup = entry.value;

            final isRecurringGroup =
                appointmentGroup.length > 1 &&
                appointmentGroup.first['is_recurring'] == true;

            if (isRecurringGroup) {
              final primaryAppointment = appointmentGroup.first;
              final statusData = AppointmentStatusUtils.calculateStatus(
                appointment: primaryAppointment,
                userType: parentConfig.userType,
                tabConfig: tabConfig,
              );

              return GroupedRecurringCard(
                appointments: appointmentGroup,
                statusText: statusData['statusText'],
                statusColor: statusData['statusColor'],
                statusBackgroundColor: statusData['statusBackgroundColor'],
                statusBorderColor: statusData['statusBorderColor'],
                primaryButtonText:
                    statusData['overridePrimaryButtonText'] ?? false
                        ? statusData['primaryButtonText']
                        : tabConfig?.primaryButtonText ??
                            parentConfig.primaryButtonText,
                secondaryButtonText:
                    tabConfig?.secondaryButtonText ??
                    parentConfig.secondaryButtonText,
                showChatButton:
                    tabConfig?.showChatButton ?? parentConfig.showChatButton,
                showMoreMenu:
                    tabConfig?.showMoreMenu ?? parentConfig.showMoreMenu,
                showPrimaryButton: true,
                isPrimaryButtonEnabled: statusData['isPrimaryButtonEnabled'],
                isPrimaryButtonLoading:
                    (tabConfig?.isPrimaryButtonLoading ??
                            parentConfig.isPrimaryButtonLoading)
                        ?.call(primaryAppointment) ??
                    false,
                isSecondaryButtonLoading:
                    (tabConfig?.isSecondaryButtonLoading ??
                            parentConfig.isSecondaryButtonLoading)
                        ?.call(primaryAppointment) ??
                    false,
                isChatButtonLoading:
                    (tabConfig?.isChatButtonLoading ??
                            parentConfig.isChatButtonLoading)
                        ?.call(primaryAppointment) ??
                    false,
                showRescheduledTime:
                    tabConfig?.showRescheduledTime ??
                    parentConfig.showRescheduledTime,
                moreMenuWidget:
                    tabConfig?.moreMenuBuilder?.call(
                      primaryAppointment['_id'],
                      index,
                      controllers,
                      primaryAppointment,
                    ) ??
                    parentConfig.moreMenuBuilder?.call(
                      primaryAppointment['_id'],
                      index,
                      controllers,
                      primaryAppointment,
                    ),
                popupController:
                    ((tabConfig?.showMoreMenu ?? parentConfig.showMoreMenu) &&
                            index < controllers.length)
                        ? controllers[index]
                        : null,
                buttonAnimationController: buttonAnimationController,
                buttonAnimation: buttonAnimation,
                onPrimaryButtonPressed:
                    () => (tabConfig?.onPrimaryButtonPressed ??
                        parentConfig.onPrimaryButtonPressed)(
                      primaryAppointment,
                    ),
                onSecondaryButtonPressed:
                    (tabConfig?.onSecondaryButtonPressed ??
                                parentConfig.onSecondaryButtonPressed) !=
                            null
                        ? () => (tabConfig?.onSecondaryButtonPressed ??
                            parentConfig.onSecondaryButtonPressed)!(
                          primaryAppointment,
                        )
                        : null,
              );
            } else {
              final appointment = appointmentGroup.first;
              final statusData = AppointmentStatusUtils.calculateStatus(
                appointment: appointment,
                userType: parentConfig.userType,
                tabConfig: tabConfig,
              );

              return GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder:
                          (context) => AppointmentOverview(
                            appointmentId: appointment['_id'],
                          ),
                    ),
                  );
                },
                child: AppointmentCardWidget(
                  appointment: appointment,
                  statusText: statusData['statusText'],
                  statusColor: statusData['statusColor'],
                  statusBackgroundColor: statusData['statusBackgroundColor'],
                  statusBorderColor: statusData['statusBorderColor'],
                  primaryButtonText:
                      statusData['overridePrimaryButtonText'] ?? false
                          ? statusData['primaryButtonText']
                          : tabConfig?.primaryButtonText ??
                              parentConfig.primaryButtonText,
                  secondaryButtonText:
                      tabConfig?.secondaryButtonText ??
                      parentConfig.secondaryButtonText,
                  showChatButton:
                      tabConfig?.showChatButton ?? parentConfig.showChatButton,
                  showMoreMenu:
                      tabConfig?.showMoreMenu ?? parentConfig.showMoreMenu,
                  isPrimaryButtonEnabled: statusData['isPrimaryButtonEnabled'],
                  isPrimaryButtonLoading:
                      (tabConfig?.isPrimaryButtonLoading ??
                              parentConfig.isPrimaryButtonLoading)
                          ?.call(appointment) ??
                      false,
                  isSecondaryButtonLoading:
                      (tabConfig?.isSecondaryButtonLoading ??
                              parentConfig.isSecondaryButtonLoading)
                          ?.call(appointment) ??
                      false,
                  isChatButtonLoading:
                      (tabConfig?.isChatButtonLoading ??
                              parentConfig.isChatButtonLoading)
                          ?.call(appointment) ??
                      false,
                  primaryButtonFontSize:
                      tabConfig?.primaryButtonFontSize ??
                      parentConfig.primaryButtonFontSize,
                  secondaryButtonFontSize:
                      tabConfig?.secondaryButtonFontSize ??
                      parentConfig.secondaryButtonFontSize,
                  showRescheduledTime:
                      tabConfig?.showRescheduledTime ??
                      parentConfig.showRescheduledTime,
                  moreMenuWidget:
                      tabConfig?.moreMenuBuilder?.call(
                        appointment['_id'],
                        index,
                        controllers,
                        appointment,
                      ) ??
                      parentConfig.moreMenuBuilder?.call(
                        appointment['_id'],
                        index,
                        controllers,
                        appointment,
                      ),
                  popupController:
                      ((tabConfig?.showMoreMenu ?? parentConfig.showMoreMenu) &&
                              index < controllers.length)
                          ? controllers[index]
                          : null,
                  buttonAnimationController: buttonAnimationController,
                  buttonAnimation: buttonAnimation,
                  onPrimaryButtonPressed:
                      () => (tabConfig?.onPrimaryButtonPressed ??
                          parentConfig.onPrimaryButtonPressed)(appointment),
                  onSecondaryButtonPressed:
                      (tabConfig?.onSecondaryButtonPressed ??
                                  parentConfig.onSecondaryButtonPressed) !=
                              null
                          ? () => (tabConfig?.onSecondaryButtonPressed ??
                              parentConfig.onSecondaryButtonPressed)!(
                            appointment,
                          )
                          : null,
                ),
              );
            }
          },
        ),
      );
    } else {
      // Regular list view

      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.03,
            vertical: screenHeight * 0.01,
          ),
          itemCount: displayAppointments.length,
          itemBuilder: (context, index) {
            final appointment = displayAppointments[index];
            final statusData = AppointmentStatusUtils.calculateStatus(
              appointment: appointment,
              userType: parentConfig.userType,
              tabConfig: tabConfig,
            );

            return GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder:
                        (context) => AppointmentOverview(
                          appointmentId: appointment['_id'],
                        ),
                  ),
                );
              },
              child: AppointmentCardWidget(
                appointment: appointment,
                statusText: statusData['statusText'],
                statusColor: statusData['statusColor'],
                statusBackgroundColor: statusData['statusBackgroundColor'],
                statusBorderColor: statusData['statusBorderColor'],
                primaryButtonText:
                    statusData['overridePrimaryButtonText'] ?? false
                        ? statusData['primaryButtonText']
                        : tabConfig?.primaryButtonText ??
                            parentConfig.primaryButtonText,
                secondaryButtonText:
                    tabConfig?.secondaryButtonText ??
                    parentConfig.secondaryButtonText,
                showChatButton:
                    tabConfig?.showChatButton ?? parentConfig.showChatButton,
                showMoreMenu:
                    tabConfig?.showMoreMenu ?? parentConfig.showMoreMenu,
                isPrimaryButtonEnabled: statusData['isPrimaryButtonEnabled'],
                showRescheduledTime:
                    tabConfig?.showRescheduledTime ??
                    parentConfig.showRescheduledTime,
                moreMenuWidget:
                    tabConfig?.moreMenuBuilder?.call(
                      appointment['_id'],
                      index,
                      controllers,
                      appointment,
                    ) ??
                    parentConfig.moreMenuBuilder?.call(
                      appointment['_id'],
                      index,
                      controllers,
                      appointment,
                    ),
                popupController:
                    ((tabConfig?.showMoreMenu ?? parentConfig.showMoreMenu) &&
                            index < controllers.length)
                        ? controllers[index]
                        : null,
                buttonAnimationController: buttonAnimationController,
                buttonAnimation: buttonAnimation,
                onPrimaryButtonPressed:
                    () => (tabConfig?.onPrimaryButtonPressed ??
                        parentConfig.onPrimaryButtonPressed)(appointment),
                onSecondaryButtonPressed:
                    (tabConfig?.onSecondaryButtonPressed ??
                                parentConfig.onSecondaryButtonPressed) !=
                            null
                        ? () => (tabConfig?.onSecondaryButtonPressed ??
                            parentConfig.onSecondaryButtonPressed)!(appointment)
                        : null,
              ),
            );
          },
        ),
      );
    }
  }
}
