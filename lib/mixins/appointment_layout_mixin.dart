import 'package:flutter/material.dart';
import 'package:leaf_em/models/appointment_card_data.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/services/layout_storage_service.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:uuid/uuid.dart';

/// Mixin that provides reusable appointment layout functionality
/// for both parent and sitter appointment screens
mixin AppointmentLayoutMixin<T extends StatefulWidget> on State<T> {
  // Common properties that implementing classes should define
  Map<String, dynamic> get stats;
  set stats(Map<String, dynamic> value);
  bool get isLoading;
  set isLoading(bool value);
  List<AppointmentCardData> get appointmentCards;
  set appointmentCards(List<AppointmentCardData> value);
  bool get isFolderMode;
  set isFolderMode(bool value);
  String get userType; // 'plant_parent' or 'plant_sitter'
  Uuid get uuid;

  /// Get current user ID from UserBloc
  String? getCurrentUserId() {
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      return userState.user.id;
    }
    return null;
  }

  /// Save current layout to SharedPreferences
  Future<void> saveLayout() async {
    final userId = getCurrentUserId();
    if (userId != null) {
      await LayoutStorageService.saveLayout(userId, appointmentCards);
      await LayoutStorageService.saveFolderMode(userId, isFolderMode);
    }
  }

  /// Load saved layout from SharedPreferences
  Future<void> loadSavedLayout() async {
    final userId = getCurrentUserId();
    if (userId != null) {
      // Load saved folder mode
      final savedFolderMode = await LayoutStorageService.loadFolderMode(userId);
      setState(() {
        isFolderMode = savedFolderMode;
      });

      // Load saved layout
      final savedCards = await LayoutStorageService.loadLayout(userId);
      if (savedCards != null && savedCards.isNotEmpty) {
        setState(() {
          appointmentCards = restoreCardCallbacks(savedCards);
        });
      }
    }
  }

  /// Restore onTap callbacks for loaded cards
  List<AppointmentCardData> restoreCardCallbacks(
    List<AppointmentCardData> cards,
  ) {
    return cards.map((card) {
      if (card.isFolder) {
        // For folders, restore children recursively and set empty onTap
        final restoredChildren =
            card.children != null ? restoreCardCallbacks(card.children!) : null;

        return card.copyWith(
          children: restoredChildren,
          onTap: () {}, // Folders use onFolderTap instead
        );
      } else {
        // For regular cards, restore the original onTap callback
        return getOriginalCard(card.title) ?? card;
      }
    }).toList();
  }

  /// Get original card with proper onTap callback based on title
  /// This method should be implemented by the using class
  AppointmentCardData? getOriginalCard(String title);

  /// Get the count for a specific card title based on current stats
  String getCountForCard(String title) {
    switch (title) {
      case 'Requested':
        return stats['requested_appointments']?.toString() ?? '0';
      case 'Accepted':
        return stats['accepted_appointments']?.toString() ?? '0';
      case 'Pending':
        return stats['pending_appointments']?.toString() ?? '0';
      case 'Confirmed':
        return stats['confirmed_appointments']?.toString() ?? '0';
      case 'In Progress':
        return stats['in_progress_appointments']?.toString() ?? '0';
      case 'Completed':
        return stats['completed_appointments']?.toString() ?? '0';
      case 'Cancelled':
        return stats['cancelled_appointments']?.toString() ?? '0';
      case 'Missed':
        return stats['missed_appointments']?.toString() ?? '0';
      case 'Rejected':
        return stats['rejected_appointments']?.toString() ?? '0';
      case 'Rescheduled':
        return stats['rescheduled_appointments']?.toString() ?? '0';
      case 'Refunded':
        return stats['refunded_appointments']?.toString() ?? '0';
      case 'Upcoming':
        return stats['upcoming_appointments']?.toString() ?? '0';
      case 'Negotiated':
        return stats['negotiated_appointments']?.toString() ?? '0';
      default:
        return '0';
    }
  }

  /// Update existing cards with new stats and loading state without changing their order or IDs
  void updateCardData() {
    setState(() {
      appointmentCards =
          appointmentCards.map((card) {
            if (card.isFolder) {
              // For folders, update children recursively
              final updatedChildren =
                  card.children
                      ?.map((child) => updateSingleCard(child))
                      .toList();
              return card.copyWith(
                children: updatedChildren,
                isLoading: isLoading,
              );
            } else {
              // For regular cards, update with new stats
              return updateSingleCard(card);
            }
          }).toList();
    });
  }

  /// Update a single card with new stats and loading state
  AppointmentCardData updateSingleCard(AppointmentCardData card) {
    final newCount = getCountForCard(card.title);
    return card.copyWith(count: newCount, isLoading: isLoading);
  }

  /// Reset layout to original order
  void resetLayout() {
    setState(() {
      isFolderMode = false; // Reset to reorder mode
      initializeAppointmentCards(); // Reset to original order
    });
    saveLayout(); // Save the reset layout
  }

  /// Initialize appointment cards - should be implemented by the using class
  void initializeAppointmentCards();

  /// Handle reordering of cards
  void onReorder(int oldIndex, int newIndex) {
    setState(() {
      // Use the exact same logic as the official example
      appointmentCards.insert(newIndex, appointmentCards.removeAt(oldIndex));
    });
    saveLayout(); // Save layout after reordering
  }

  /// Handle dropping cards (for folder creation or reordering)
  void onDrop(AppointmentCardData draggedCard, AppointmentCardData targetCard) {
    if (targetCard.isFolder) {
      // Add to existing folder
      setState(() {
        final folderIndex = appointmentCards.indexWhere(
          (card) => card.id == targetCard.id,
        );
        if (folderIndex != -1) {
          appointmentCards[folderIndex] = appointmentCards[folderIndex]
              .addChild(draggedCard);
          // Remove the dragged card from its current position
          appointmentCards.removeWhere((card) => card.id == draggedCard.id);
        }
      });
      saveLayout(); // Save layout after adding to folder
    } else {
      // Check if we're just reordering (same card)
      if (draggedCard.id == targetCard.id) {
        return; // No change needed
      }

      if (isFolderMode) {
        createFolder(draggedCard, targetCard);
      } else {
        // Simple reordering (swapping positions)
        setState(() {
          final targetIndex = appointmentCards.indexWhere(
            (card) => card.id == targetCard.id,
          );
          final draggedIndex = appointmentCards.indexWhere(
            (card) => card.id == draggedCard.id,
          );

          if (targetIndex != -1 && draggedIndex != -1) {
            // Swap the positions
            appointmentCards[targetIndex] = draggedCard;
            appointmentCards[draggedIndex] = targetCard;
          }
        });
        saveLayout(); // Save layout after swapping
      }
    }
  }

  /// Create a new folder with two cards
  void createFolder(AppointmentCardData card1, AppointmentCardData card2) {
    // This method should be implemented by the using class to show the folder name dialog
    // and handle the folder creation logic
    onCreateFolder(card1, card2);
  }

  /// Callback for folder creation - should be implemented by the using class
  void onCreateFolder(AppointmentCardData card1, AppointmentCardData card2);

  /// Handle folder tap - should be implemented by the using class
  void onFolderTap(AppointmentCardData folderData);

  /// Toggle between folder mode and reorder mode
  void toggleFolderMode() {
    setState(() {
      isFolderMode = !isFolderMode;
    });
    saveLayout(); // Save layout after toggling mode
  }
}
