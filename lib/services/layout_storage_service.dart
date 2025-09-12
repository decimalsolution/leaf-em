import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leaf_em/models/appointment_card_data.dart';

class LayoutStorageService {
  static const String _layoutKeyPrefix = 'appointment_layout_';
  static const String _folderModeKeyPrefix = 'folder_mode_';

  /// Save the appointment cards layout for a specific user
  static Future<void> saveLayout(
    String userId,
    List<AppointmentCardData> cards,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '$_layoutKeyPrefix$userId';

      // Convert cards to JSON-serializable format
      final cardsJson = cards.map((card) => _cardToJson(card)).toList();
      final jsonString = jsonEncode(cardsJson);

      await prefs.setString(key, jsonString);
    } catch (e) {
      print('Error saving layout: $e');
    }
  }

  /// Load the appointment cards layout for a specific user
  static Future<List<AppointmentCardData>?> loadLayout(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '$_layoutKeyPrefix$userId';
      final jsonString = prefs.getString(key);

      if (jsonString == null) return null;

      final List<dynamic> cardsJson = jsonDecode(jsonString);
      return cardsJson.map((json) => _cardFromJson(json)).toList();
    } catch (e) {
      print('Error loading layout: $e');
      return null;
    }
  }

  /// Save the folder mode state for a specific user
  static Future<void> saveFolderMode(String userId, bool isFolderMode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '$_folderModeKeyPrefix$userId';
      await prefs.setBool(key, isFolderMode);
    } catch (e) {
      print('Error saving folder mode: $e');
    }
  }

  /// Load the folder mode state for a specific user
  static Future<bool> loadFolderMode(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '$_folderModeKeyPrefix$userId';
      return prefs.getBool(key) ?? false;
    } catch (e) {
      print('Error loading folder mode: $e');
      return false;
    }
  }

  /// Clear layout data for a specific user
  static Future<void> clearLayout(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final layoutKey = '$_layoutKeyPrefix$userId';
      final folderModeKey = '$_folderModeKeyPrefix$userId';

      await prefs.remove(layoutKey);
      await prefs.remove(folderModeKey);
    } catch (e) {
      print('Error clearing layout: $e');
    }
  }

  /// Convert AppointmentCardData to JSON-serializable format
  static Map<String, dynamic> _cardToJson(AppointmentCardData card) {
    return {
      'id': card.id,
      'title': card.title,
      'subtitle': card.subtitle,
      'icon': card.icon.codePoint,
      'color': card.color.value,
      'count': card.count,
      'isLoading': card.isLoading,
      'isFolder': card.isFolder,
      'folderName': card.folderName,
      'children': card.children?.map((child) => _cardToJson(child)).toList(),
    };
  }

  /// Convert JSON back to AppointmentCardData
  static AppointmentCardData _cardFromJson(Map<String, dynamic> json) {
    final children =
        json['children'] != null
            ? (json['children'] as List)
                .map((child) => _cardFromJson(child))
                .toList()
            : null;

    return AppointmentCardData(
      id: json['id'],
      title: json['title'],
      subtitle: json['subtitle'],
      icon: IconData(json['icon'], fontFamily: 'MaterialIcons'),
      color: Color(json['color']),
      count: json['count'],
      isLoading: json['isLoading'] ?? false,
      isFolder: json['isFolder'] ?? false,
      folderName: json['folderName'],
      children: children,
      onTap: () {}, // Will be restored by the parent widget
    );
  }
}
