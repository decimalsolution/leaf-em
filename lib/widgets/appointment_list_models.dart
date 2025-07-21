import 'package:flutter/material.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';

// Configuration model for the empty-state widget that can be reused across the app.
class EmptyStateConfig {
  final String title;
  final String subtitle;
  final String imageAsset;
  final String buttonText;
  final String buttonIconAsset;
  final VoidCallback onButtonPressed;
  final String infoText;
  final IconData infoIcon;
  final bool isSitterEmptyState;

  const EmptyStateConfig({
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.buttonText,
    required this.buttonIconAsset,
    required this.onButtonPressed,
    required this.infoText,
    required this.infoIcon,
    this.isSitterEmptyState = false,
  });
}

// Configuration for an individual tab within AppointmentListScreen.
class AppointmentTabConfig {
  final String tabName;
  final String userType;
  final String appointmentSlotStatus;
  final String? appointmentApprovalStatus;
  final String? cancelledBy;
  final String? statusText;
  final Color? statusColor;
  final Color? statusBackgroundColor;
  final Color? statusBorderColor;
  final String primaryButtonText;
  final String? secondaryButtonText;
  final bool showChatButton;
  final bool showMoreMenu;
  final bool isPrimaryButtonEnabled;
  final double primaryButtonFontSize;
  final double secondaryButtonFontSize;
  final bool showRescheduledTime;
  final Function(Map<String, dynamic> appointment) onPrimaryButtonPressed;
  final Function(Map<String, dynamic> appointment)? onSecondaryButtonPressed;
  final bool Function(Map<String, dynamic> appointment)? isPrimaryButtonLoading;
  final bool Function(Map<String, dynamic> appointment)?
  isSecondaryButtonLoading;
  final bool Function(Map<String, dynamic> appointment)? isChatButtonLoading;
  final Widget Function(
    String appointmentId,
    int index,
    List<CustomPopupMenuController> controllers,
    Map<String, dynamic> appointment,
  )?
  moreMenuBuilder;
  final EmptyStateConfig emptyStateConfig;

  const AppointmentTabConfig({
    required this.tabName,
    required this.userType,
    required this.appointmentSlotStatus,
    this.appointmentApprovalStatus,
    this.cancelledBy,
    this.statusText,
    this.statusColor,
    this.statusBackgroundColor,
    this.statusBorderColor,
    required this.primaryButtonText,
    this.secondaryButtonText,
    this.showChatButton = true,
    this.showMoreMenu = false,
    this.isPrimaryButtonEnabled = true,
    this.primaryButtonFontSize = 14,
    this.secondaryButtonFontSize = 14,
    this.showRescheduledTime = false,
    required this.onPrimaryButtonPressed,
    this.onSecondaryButtonPressed,
    this.isPrimaryButtonLoading,
    this.isSecondaryButtonLoading,
    this.isChatButtonLoading,
    this.moreMenuBuilder,
    required this.emptyStateConfig,
  });
}

// Top-level configuration passed into AppointmentListScreen.
class AppointmentListConfig {
  final String title;
  final String userType;
  final String appointmentSlotStatus;
  final String? appointmentApprovalStatus;
  final String? cancelledBy;
  final String primaryButtonText;
  final String? secondaryButtonText;
  final bool showChatButton;
  final bool showMoreMenu;
  final double primaryButtonFontSize;
  final double secondaryButtonFontSize;
  final bool showRescheduledTime;
  final Function(Map<String, dynamic> appointment) onPrimaryButtonPressed;
  final Function(Map<String, dynamic> appointment)? onSecondaryButtonPressed;
  final bool Function(Map<String, dynamic> appointment)? isPrimaryButtonLoading;
  final bool Function(Map<String, dynamic> appointment)?
  isSecondaryButtonLoading;
  final bool Function(Map<String, dynamic> appointment)? isChatButtonLoading;
  final Widget Function(
    String appointmentId,
    int index,
    List<CustomPopupMenuController> controllers,
    Map<String, dynamic> appointment,
  )?
  moreMenuBuilder;
  final EmptyStateConfig emptyStateConfig;
  final List<AppointmentTabConfig>? tabs;
  final bool showTabs;

  const AppointmentListConfig({
    required this.title,
    required this.userType,
    required this.appointmentSlotStatus,
    this.appointmentApprovalStatus,
    this.cancelledBy,
    required this.primaryButtonText,
    this.secondaryButtonText,
    this.showChatButton = true,
    this.showMoreMenu = false,
    this.primaryButtonFontSize = 14,
    this.secondaryButtonFontSize = 14,
    this.showRescheduledTime = false,
    required this.onPrimaryButtonPressed,
    this.onSecondaryButtonPressed,
    this.isPrimaryButtonLoading,
    this.isSecondaryButtonLoading,
    this.isChatButtonLoading,
    this.moreMenuBuilder,
    required this.emptyStateConfig,
    this.tabs,
    this.showTabs = false,
  });
}
