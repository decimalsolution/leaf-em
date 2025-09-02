import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/models/appointment_card_data.dart';

class FolderViewDialog extends StatefulWidget {
  final AppointmentCardData folderData;
  final Function(AppointmentCardData, int)? onReorder;
  final Function(AppointmentCardData)? onRemoveFromFolder;

  const FolderViewDialog({
    super.key,
    required this.folderData,
    this.onReorder,
    this.onRemoveFromFolder,
  });

  @override
  State<FolderViewDialog> createState() => _FolderViewDialogState();
}

class _FolderViewDialogState extends State<FolderViewDialog> {
  late List<AppointmentCardData> _items;

  @override
  void initState() {
    super.initState();
    _items = List.from(widget.folderData.children ?? []);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Center(
        child: GestureDetector(
          onTap: () {}, // Prevent tap from bubbling up
          child: Container(
            width: MediaQuery.of(context).size.width * 0.85,
            height:
                MediaQuery.of(context).size.width *
                0.85 *
                (3 / 2), // 3:2 aspect ratio
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 30,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: Column(
              children: [
                // iOS-style header with folder name
                Container(
                  padding: const EdgeInsets.only(top: 20, bottom: 16),
                  child: Text(
                    widget.folderData.title,
                    style: TextStyle(
                      color: AppColors.darkGreen,
                      fontSize: 18,
                      fontFamily: 'Outfit-SemiBold',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                // Content area with 2x2 grid
                Expanded(
                  child:
                      _items.isEmpty ? _buildEmptyState() : _buildFolderGrid(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.gray.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.folder_open_rounded,
              size: 40,
              color: AppColors.gray.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Folder is empty',
            style: TextStyle(
              color: AppColors.darkGreen,
              fontSize: 16,
              fontFamily: 'Outfit-SemiBold',
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Drag items here to organize them',
            style: TextStyle(
              color: AppColors.gray,
              fontSize: 14,
              fontFamily: 'Outfit-Regular',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFolderGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.0, // Square cards
        ),
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final item = _items[index];
          return GestureDetector(
            onTap: item.onTap,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top row with icon and count
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: item.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(item.icon, color: item.color, size: 20),
                      ),
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: item.color,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            item.count,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontFamily: 'Outfit-SemiBold',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Bottom section with title and subtitle
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          color: AppColors.darkGreen,
                          fontSize: 14,
                          fontFamily: 'Outfit-SemiBold',
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.subtitle,
                        style: TextStyle(
                          color: AppColors.gray,
                          fontSize: 11,
                          fontFamily: 'Outfit-Regular',
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
