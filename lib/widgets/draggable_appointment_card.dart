import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/models/appointment_card_data.dart';

class DraggableAppointmentCard extends StatelessWidget {
  final AppointmentCardData data;
  final VoidCallback? onFolderTap;
  final bool isDragging;

  const DraggableAppointmentCard({
    super.key,
    required this.data,
    this.onFolderTap,
    this.isDragging = false,
  });

  @override
  Widget build(BuildContext context) {
    return Draggable<AppointmentCardData>(
      data: data,
      feedback: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(20),
        child: _buildCardContent(opacity: 0.8),
      ),
      childWhenDragging: Material(
        elevation: 2,
        borderRadius: BorderRadius.circular(20),
        child: _buildCardContent(opacity: 0.3),
      ),
      child: Material(
        elevation: isDragging ? 8 : 2,
        borderRadius: BorderRadius.circular(20),
        child: _buildCardContent(),
      ),
    );
  }

  Widget _buildCardContent({double opacity = 1.0}) {
    return Container(
      padding: const EdgeInsets.all(20),
      constraints: const BoxConstraints(minHeight: 140), // Set minimum height
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(opacity),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05 * opacity),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: data.color.withOpacity(0.1 * opacity),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  data.isFolder ? Icons.folder_rounded : data.icon,
                  color: data.color.withOpacity(opacity),
                  size: 24,
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: data.color.withOpacity(opacity),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child:
                      data.isLoading
                          ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white.withOpacity(opacity),
                              ),
                            ),
                          )
                          : Text(
                            data.count,
                            style: TextStyle(
                              color: Colors.white.withOpacity(opacity),
                              fontSize: 14,
                              fontFamily: 'Outfit-SemiBold',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            data.title,
            style: TextStyle(
              color: AppColors.darkGreen.withOpacity(opacity),
              fontSize: 16,
              fontFamily: 'Outfit-SemiBold',
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 32, // Fixed height for 2 lines
            child: Text(
              data.subtitle,
              style: TextStyle(
                color: AppColors.gray.withOpacity(opacity),
                fontSize: 12,
                fontFamily: 'Outfit-Regular',
                height: 1.2, // Line height
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Show folder indicator
          if (data.isFolder) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.folder_open_rounded,
                  size: 16,
                  color: AppColors.gray.withOpacity(opacity),
                ),
                const SizedBox(width: 4),
                Text(
                  'Tap to view',
                  style: TextStyle(
                    color: AppColors.gray.withOpacity(opacity),
                    fontSize: 10,
                    fontFamily: 'Outfit-Regular',
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class DragTargetAppointmentCard extends StatefulWidget {
  final AppointmentCardData data;
  final VoidCallback? onFolderTap;
  final Function(AppointmentCardData, AppointmentCardData)? onDrop;
  final bool isFolderMode;

  const DragTargetAppointmentCard({
    super.key,
    required this.data,
    this.onFolderTap,
    this.onDrop,
    this.isFolderMode = false,
  });

  @override
  State<DragTargetAppointmentCard> createState() =>
      _DragTargetAppointmentCardState();
}

class _DragTargetAppointmentCardState extends State<DragTargetAppointmentCard> {
  bool _isDragTarget = false;

  @override
  Widget build(BuildContext context) {
    Widget cardContent = DragTarget<AppointmentCardData>(
      onWillAccept: (draggedData) {
        print('onWillAccept: ${draggedData?.title} -> ${widget.data.title}');
        // Don't accept if it's the same card or if it's already in this folder
        if (draggedData == null ||
            draggedData.id == widget.data.id ||
            (widget.data.isFolder &&
                widget.data.childrenIds.contains(draggedData.id))) {
          print('Rejecting drop: same card or already in folder');
          return false;
        }
        print('Accepting drop');
        return true;
      },
      onAccept: (draggedData) {
        print('onAccept called: ${draggedData.title} -> ${widget.data.title}');
        if (widget.onDrop != null) {
          widget.onDrop!(draggedData, widget.data);
        }
      },
      onMove: (details) {
        setState(() {
          _isDragTarget = true;
        });
      },
      onLeave: (draggedData) {
        setState(() {
          _isDragTarget = false;
        });
      },
      builder: (context, candidateData, rejectedData) {
        return GestureDetector(
          onTap: widget.data.isFolder ? widget.onFolderTap : widget.data.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(20),
            constraints: const BoxConstraints(
              minHeight: 140,
            ), // Set minimum height
            decoration: BoxDecoration(
              color:
                  _isDragTarget
                      ? widget.data.color.withOpacity(0.1)
                      : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border:
                  _isDragTarget
                      ? Border.all(
                        color: widget.data.color,
                        width: 2,
                        style: BorderStyle.solid,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.max,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: widget.data.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        widget.data.isFolder
                            ? Icons.folder_rounded
                            : widget.data.icon,
                        color: widget.data.color,
                        size: 24,
                      ),
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: widget.data.color,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child:
                            widget.data.isLoading
                                ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                                : Text(
                                  widget.data.count,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontFamily: 'Outfit-SemiBold',
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  widget.data.title,
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontSize: 16,
                    fontFamily: 'Outfit-SemiBold',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 32, // Fixed height for 2 lines
                  child: Text(
                    widget.data.subtitle,
                    style: TextStyle(
                      color: AppColors.gray,
                      fontSize: 12,
                      fontFamily: 'Outfit-Regular',
                      height: 1.2, // Line height
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                // Show drop indicator
                if (_isDragTarget) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: widget.data.color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.data.isFolder
                          ? 'Drop to add to folder'
                          : widget.isFolderMode
                          ? 'Drop to create folder'
                          : 'Drop to reorder',
                      style: TextStyle(
                        color: widget.data.color,
                        fontSize: 10,
                        fontFamily: 'Outfit-SemiBold',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );

    // If in folder mode, wrap with Draggable
    if (widget.isFolderMode) {
      return Draggable<AppointmentCardData>(
        data: widget.data,
        feedback: Material(
          elevation: 8,
          borderRadius: BorderRadius.circular(20),
          child: _buildCardContent(opacity: 0.8),
        ),
        childWhenDragging: Material(
          elevation: 2,
          borderRadius: BorderRadius.circular(20),
          child: _buildCardContent(opacity: 0.3),
        ),
        child: cardContent,
      );
    } else {
      return cardContent;
    }
  }

  Widget _buildCardContent({double opacity = 1.0}) {
    return Container(
      padding: const EdgeInsets.all(20),
      constraints: const BoxConstraints(minHeight: 140), // Set minimum height
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(opacity),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05 * opacity),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: widget.data.color.withOpacity(0.1 * opacity),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  widget.data.isFolder
                      ? Icons.folder_rounded
                      : widget.data.icon,
                  color: widget.data.color.withOpacity(opacity),
                  size: 24,
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: widget.data.color.withOpacity(opacity),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child:
                      widget.data.isLoading
                          ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white.withOpacity(opacity),
                              ),
                            ),
                          )
                          : Text(
                            widget.data.count,
                            style: TextStyle(
                              color: Colors.white.withOpacity(opacity),
                              fontSize: 14,
                              fontFamily: 'Outfit-SemiBold',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            widget.data.title,
            style: TextStyle(
              color: AppColors.darkGreen.withOpacity(opacity),
              fontSize: 16,
              fontFamily: 'Outfit-SemiBold',
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 32, // Fixed height for 2 lines
            child: Text(
              widget.data.subtitle,
              style: TextStyle(
                color: AppColors.gray.withOpacity(opacity),
                fontSize: 12,
                fontFamily: 'Outfit-Regular',
                height: 1.2, // Line height
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
