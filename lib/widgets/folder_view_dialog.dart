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
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: widget.folderData.color.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: widget.folderData.color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.folder_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.folderData.title,
                          style: TextStyle(
                            color: AppColors.darkGreen,
                            fontSize: 20,
                            fontFamily: 'Outfit-SemiBold',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_items.length} items',
                          style: TextStyle(
                            color: AppColors.gray,
                            fontSize: 14,
                            fontFamily: 'Outfit-Regular',
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: AppColors.gray,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child:
                  _items.isEmpty ? _buildEmptyState() : _buildFolderContent(),
            ),
          ],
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
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.gray.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.folder_open_rounded,
              size: 48,
              color: AppColors.gray,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Folder is empty',
            style: TextStyle(
              color: AppColors.gray,
              fontSize: 18,
              fontFamily: 'Outfit-SemiBold',
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Drag items here to organize them',
            style: TextStyle(
              color: AppColors.gray.withOpacity(0.7),
              fontSize: 14,
              fontFamily: 'Outfit-Regular',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFolderContent() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Contents',
            style: TextStyle(
              color: AppColors.darkGreen,
              fontSize: 16,
              fontFamily: 'Outfit-SemiBold',
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ReorderableListView.builder(
              itemCount: _items.length,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) {
                    newIndex -= 1;
                  }
                  final item = _items.removeAt(oldIndex);
                  _items.insert(newIndex, item);
                });

                if (widget.onReorder != null) {
                  widget.onReorder!(_items[newIndex], newIndex);
                }
              },
              itemBuilder: (context, index) {
                final item = _items[index];
                return Container(
                  key: ValueKey(item.id),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      // Drag handle
                      Container(
                        padding: const EdgeInsets.all(8),
                        child: Icon(
                          Icons.drag_handle_rounded,
                          color: AppColors.gray,
                          size: 20,
                        ),
                      ),

                      // Card content
                      Expanded(
                        child: GestureDetector(
                          onTap: item.onTap,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.gray.withOpacity(0.2),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.03),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: item.color.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    item.icon,
                                    color: item.color,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: TextStyle(
                                          color: AppColors.darkGreen,
                                          fontSize: 14,
                                          fontFamily: 'Outfit-SemiBold',
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.subtitle,
                                        style: TextStyle(
                                          color: AppColors.gray,
                                          fontSize: 12,
                                          fontFamily: 'Outfit-Regular',
                                        ),
                                      ),
                                    ],
                                  ),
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
                                      style: TextStyle(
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
                          ),
                        ),
                      ),

                      // Remove button
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _items.removeAt(index);
                          });
                          if (widget.onRemoveFromFolder != null) {
                            widget.onRemoveFromFolder!(item);
                          }
                        },
                        icon: Icon(
                          Icons.remove_circle_outline_rounded,
                          color: AppColors.coral,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
