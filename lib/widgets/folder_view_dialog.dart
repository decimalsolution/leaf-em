import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/models/appointment_card_data.dart';

class FolderViewDialog extends StatefulWidget {
  final AppointmentCardData folderData;
  final Function(AppointmentCardData, int)? onReorder;
  final Function(AppointmentCardData)? onRemoveFromFolder;
  final Function(String)? onFolderNameChanged;
  final Function(IconData)? onFolderIconChanged;

  const FolderViewDialog({
    super.key,
    required this.folderData,
    this.onReorder,
    this.onRemoveFromFolder,
    this.onFolderNameChanged,
    this.onFolderIconChanged,
  });

  @override
  State<FolderViewDialog> createState() => _FolderViewDialogState();
}

class _FolderViewDialogState extends State<FolderViewDialog>
    with TickerProviderStateMixin {
  late List<AppointmentCardData> _items;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  // State for editable folder name
  bool _isEditingName = false;
  late TextEditingController _nameController;
  late FocusNode _nameFocusNode;
  late String _currentFolderName;

  // State for folder icon
  late IconData _currentFolderIcon;

  // State for edit mode
  bool _isEditMode = false;

  // Predefined folder icons
  static final List<IconData> _predefinedIcons = [
    Icons.folder_rounded,
    Icons.folder_open_rounded,
    Icons.folder_copy_rounded,
    Icons.folder_shared_rounded,
    Icons.folder_special_rounded,
    Icons.folder_zip_rounded,
    Icons.inventory_2_rounded,
    Icons.archive_rounded,
    Icons.bookmark_rounded,
    Icons.collections_rounded,
    Icons.dashboard_rounded,
    Icons.grid_view_rounded,
    Icons.view_module_rounded,
    Icons.category_rounded,
    Icons.label_rounded,
    Icons.tag_rounded,
    Icons.star_rounded,
    Icons.favorite_rounded,
    Icons.work_rounded,
    Icons.home_rounded,
    Icons.school_rounded,
    Icons.medical_services_rounded,
    Icons.sports_rounded,
    Icons.music_note_rounded,
    Icons.photo_rounded,
    Icons.video_library_rounded,
    Icons.description_rounded,
    Icons.assignment_rounded,
    Icons.note_rounded,
  ];

  @override
  void initState() {
    super.initState();
    _items = List.from(widget.folderData.children ?? []);

    // Initialize current folder name and text controller
    _currentFolderName = widget.folderData.title;
    _nameController = TextEditingController(text: _currentFolderName);
    _nameFocusNode = FocusNode();

    // Initialize current folder icon
    _currentFolderIcon = widget.folderData.icon;

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _animationController.forward();
  }

  @override
  void didUpdateWidget(FolderViewDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update the current folder name and controller text if the folder data changed
    if (oldWidget.folderData.title != widget.folderData.title) {
      _currentFolderName = widget.folderData.title;
      _nameController.text = _currentFolderName;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  Future<void> _closeWithAnimation() async {
    await _animationController.reverse();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _startEditingName() {
    setState(() {
      _isEditingName = true;
    });
    _nameFocusNode.requestFocus();
  }

  void _finishEditingName() {
    setState(() {
      _isEditingName = false;
    });
    _nameFocusNode.unfocus();

    // Update the folder name if it changed
    final newName = _nameController.text.trim();
    if (newName.isNotEmpty && newName != _currentFolderName) {
      _currentFolderName = newName;
      widget.onFolderNameChanged?.call(newName);
    }
  }

  void _showIconPicker() {
    showDialog(
      context: context,
      builder: (context) => _buildIconPickerDialog(),
    );
  }

  void _selectIcon(IconData icon) {
    setState(() {
      _currentFolderIcon = icon;
    });
    widget.onFolderIconChanged?.call(icon);
    Navigator.of(context).pop();
  }

  void _toggleEditMode() {
    setState(() {
      _isEditMode = !_isEditMode;
    });
  }

  void _removeItemFromFolder(AppointmentCardData item) {
    setState(() {
      _items.removeWhere((element) => element.id == item.id);
    });
    widget.onRemoveFromFolder?.call(item);
  }

  void _openNestedFolder(AppointmentCardData nestedFolder) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder:
          (context) => FolderViewDialog(
            folderData: nestedFolder,
            onReorder: (item, newIndex) {
              // Handle reordering within nested folder if needed
            },
            onRemoveFromFolder: (item) {
              // Update the nested folder in the current folder
              setState(() {
                final nestedFolderIndex = _items.indexWhere(
                  (element) => element.id == nestedFolder.id,
                );
                if (nestedFolderIndex != -1) {
                  _items[nestedFolderIndex] = _items[nestedFolderIndex]
                      .removeChild(item.id);

                  // If nested folder becomes empty, remove it
                  if (_items[nestedFolderIndex].isEmpty) {
                    _items.removeAt(nestedFolderIndex);
                  }
                }
              });

              // Also notify the parent to update the main folder
              widget.onRemoveFromFolder?.call(item);
            },
            onFolderNameChanged: (newName) {
              setState(() {
                final nestedFolderIndex = _items.indexWhere(
                  (element) => element.id == nestedFolder.id,
                );
                if (nestedFolderIndex != -1) {
                  _items[nestedFolderIndex] = _items[nestedFolderIndex]
                      .copyWith(title: newName, folderName: newName);
                }
              });
            },
            onFolderIconChanged: (newIcon) {
              setState(() {
                final nestedFolderIndex = _items.indexWhere(
                  (element) => element.id == nestedFolder.id,
                );
                if (nestedFolderIndex != -1) {
                  _items[nestedFolderIndex] = _items[nestedFolderIndex]
                      .copyWith(icon: newIcon);
                }
              });
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Stack(
        children: [
          // Background that handles tap dismissal
          GestureDetector(
            onTap: _closeWithAnimation,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.transparent,
            ),
          ),

          // Modal content
          Center(
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Opacity(
                    opacity: _opacityAnimation.value,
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
                        child: Stack(
                          children: [
                            Column(
                              children: [
                                // iOS-style header with folder name and icon
                                Container(
                                  padding: const EdgeInsets.only(
                                    top: 20,
                                    bottom: 16,
                                  ),
                                  child: Column(
                                    children: [
                                      // Top row with icon and name
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          // Clickable folder icon
                                          GestureDetector(
                                            onTap: _showIconPicker,
                                            child: Container(
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: widget.folderData.color
                                                    .withOpacity(0.1),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                  color: widget.folderData.color
                                                      .withOpacity(0.3),
                                                  width: 1,
                                                ),
                                              ),
                                              child: Icon(
                                                _currentFolderIcon,
                                                color: widget.folderData.color,
                                                size: 24,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          // Folder name
                                          _isEditingName
                                              ? IntrinsicWidth(
                                                child: TextField(
                                                  controller: _nameController,
                                                  focusNode: _nameFocusNode,
                                                  maxLength: 15,
                                                  style: TextStyle(
                                                    color: AppColors.darkGreen,
                                                    fontSize: 18,
                                                    fontFamily:
                                                        'Outfit-SemiBold',
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                  decoration: InputDecoration(
                                                    border: InputBorder.none,
                                                    contentPadding:
                                                        EdgeInsets.zero,
                                                    hintText: 'Folder name',
                                                    hintStyle: TextStyle(
                                                      color: AppColors.gray,
                                                      fontSize: 18,
                                                      fontFamily:
                                                          'Outfit-SemiBold',
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                    counterText:
                                                        '', // Hide character counter
                                                  ),
                                                  onSubmitted:
                                                      (_) =>
                                                          _finishEditingName(),
                                                  onTapOutside:
                                                      (_) =>
                                                          _finishEditingName(),
                                                ),
                                              )
                                              : GestureDetector(
                                                onTap: _startEditingName,
                                                child: Text(
                                                  _currentFolderName,
                                                  style: TextStyle(
                                                    color: AppColors.darkGreen,
                                                    fontSize: 18,
                                                    fontFamily:
                                                        'Outfit-SemiBold',
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                        ],
                                      ),
                                      // Edit mode indicator
                                      if (_isEditMode) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          'Tap items to remove them from folder',
                                          style: TextStyle(
                                            color: AppColors.gray,
                                            fontSize: 12,
                                            fontFamily: 'Outfit-Regular',
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),

                                // Content area with 2x2 grid
                                Expanded(
                                  child:
                                      _items.isEmpty
                                          ? _buildEmptyState()
                                          : _buildFolderGrid(),
                                ),
                              ],
                            ),
                            // Edit mode toggle button in top-right corner
                            Positioned(
                              top: 26,
                              right: 16,
                              child: GestureDetector(
                                onTap: _toggleEditMode,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color:
                                        _isEditMode
                                            ? AppColors.darkGreen.withOpacity(
                                              0.1,
                                            )
                                            : Colors.transparent,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(
                                    _isEditMode
                                        ? Icons.check_rounded
                                        : Icons.edit_rounded,
                                    color:
                                        _isEditMode
                                            ? AppColors.darkGreen
                                            : AppColors.gray,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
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
            onTap:
                _isEditMode
                    ? () => _removeItemFromFolder(item)
                    : item.isFolder
                    ? () => _openNestedFolder(item)
                    : item.onTap,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border:
                    _isEditMode
                        ? Border.all(
                          color: Colors.red.withOpacity(0.3),
                          width: 2,
                        )
                        : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Column(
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
                          Row(
                            children: [
                              Expanded(
                                child: Text(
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
                              ),
                              if (item.isFolder) ...[
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.folder_rounded,
                                  size: 12,
                                  color: AppColors.gray,
                                ),
                              ],
                            ],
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
                  // Transparent red overlay in edit mode
                  if (_isEditMode)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.remove_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildIconPickerDialog() {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Choose Folder Icon',
                    style: TextStyle(
                      color: AppColors.darkGreen,
                      fontSize: 18,
                      fontFamily: 'Outfit-SemiBold',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.gray.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        color: AppColors.gray,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Icons grid
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: _predefinedIcons.length,
                  itemBuilder: (context, index) {
                    final icon = _predefinedIcons[index];
                    final isSelected = icon == _currentFolderIcon;

                    return GestureDetector(
                      onTap: () => _selectIcon(icon),
                      child: Container(
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? widget.folderData.color.withOpacity(0.2)
                                  : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color:
                                isSelected
                                    ? widget.folderData.color
                                    : AppColors.gray.withOpacity(0.2),
                            width: isSelected ? 2 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          icon,
                          color:
                              isSelected
                                  ? widget.folderData.color
                                  : AppColors.gray,
                          size: 24,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            // Bottom padding
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
