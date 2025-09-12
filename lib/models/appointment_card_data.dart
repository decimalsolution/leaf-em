import 'package:flutter/material.dart';

class AppointmentCardData {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String count;
  final VoidCallback onTap;
  final bool isLoading;
  final bool isFolder;
  final List<AppointmentCardData>? children;
  final String? folderName;

  AppointmentCardData({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.count,
    required this.onTap,
    this.isLoading = false,
    this.isFolder = false,
    this.children,
    this.folderName,
  });

  // Factory constructor for creating a folder
  factory AppointmentCardData.createFolder({
    required String id,
    required String folderName,
    required List<AppointmentCardData> children,
  }) {
    final totalCount = children.fold<int>(
      0,
      (sum, child) => sum + (int.tryParse(child.count) ?? 0),
    );

    // Use the color of the first child or a default color
    final folderColor =
        children.isNotEmpty ? children.first.color : const Color(0xFF4A6A7C);

    return AppointmentCardData(
      id: id,
      title: folderName,
      subtitle: '${children.length} items',
      icon: Icons.folder_rounded,
      color: folderColor,
      count: totalCount.toString(),
      onTap: () {}, // Will be handled by the parent widget
      isFolder: true,
      children: children,
      folderName: folderName,
    );
  }

  // Copy with method for updating properties
  AppointmentCardData copyWith({
    String? id,
    String? title,
    String? subtitle,
    IconData? icon,
    Color? color,
    String? count,
    VoidCallback? onTap,
    bool? isLoading,
    bool? isFolder,
    List<AppointmentCardData>? children,
    String? folderName,
  }) {
    return AppointmentCardData(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      count: count ?? this.count,
      onTap: onTap ?? this.onTap,
      isLoading: isLoading ?? this.isLoading,
      isFolder: isFolder ?? this.isFolder,
      children: children ?? this.children,
      folderName: folderName ?? this.folderName,
    );
  }

  // Method to add a child to a folder
  AppointmentCardData addChild(AppointmentCardData child) {
    if (!isFolder) {
      throw Exception('Cannot add child to non-folder card');
    }

    final updatedChildren = List<AppointmentCardData>.from(children ?? []);
    updatedChildren.add(child);

    final totalCount = updatedChildren.fold<int>(
      0,
      (sum, c) => sum + (int.tryParse(c.count) ?? 0),
    );

    return copyWith(
      children: updatedChildren,
      subtitle: '${updatedChildren.length} items',
      count: totalCount.toString(),
    );
  }

  // Method to remove a child from a folder
  AppointmentCardData removeChild(String childId) {
    if (!isFolder) {
      throw Exception('Cannot remove child from non-folder card');
    }

    final updatedChildren =
        (children ?? []).where((child) => child.id != childId).toList();

    final totalCount = updatedChildren.fold<int>(
      0,
      (sum, c) => sum + (int.tryParse(c.count) ?? 0),
    );

    return copyWith(
      children: updatedChildren,
      subtitle: '${updatedChildren.length} items',
      count: totalCount.toString(),
    );
  }

  // Method to check if folder is empty
  bool get isEmpty => isFolder && (children?.isEmpty ?? true);

  // Method to get all children IDs (for debugging)
  List<String> get childrenIds =>
      children?.map((child) => child.id).toList() ?? [];
}
