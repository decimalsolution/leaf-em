import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user_type_bloc.dart';
import 'package:leaf_em/screens/chats/chatscreen.dart';
import 'package:leaf_em/utils/global_variables.dart';

class AppointmentCardWidget extends StatefulWidget {
  final Map<String, dynamic> appointment;
  final String? statusText;
  final Color? statusColor;
  final Color? statusBackgroundColor;
  final Color? statusBorderColor;
  final VoidCallback? onPrimaryButtonPressed;
  final VoidCallback? onSecondaryButtonPressed;
  final VoidCallback? onChatButtonPressed;
  final String primaryButtonText;
  final String? secondaryButtonText;
  final bool showChatButton;
  final bool showMoreMenu;
  final bool showPrimaryButton;
  final bool isPrimaryButtonEnabled;
  final bool isPrimaryButtonLoading;
  final bool isSecondaryButtonLoading;
  final bool isChatButtonLoading;
  final Widget? moreMenuWidget;
  final CustomPopupMenuController? popupController;
  final AnimationController? buttonAnimationController;
  final Animation<double>? buttonAnimation;
  final bool? useDefaultChatFunctionality;
  final double? primaryButtonFontSize;
  final double? secondaryButtonFontSize;
  final bool showRecurringIndicator;
  final bool showRescheduledTime;

  const AppointmentCardWidget({
    super.key,
    required this.appointment,
    this.statusText,
    this.statusColor,
    this.statusBackgroundColor,
    this.statusBorderColor,
    this.onPrimaryButtonPressed,
    this.onSecondaryButtonPressed,
    this.onChatButtonPressed,
    required this.primaryButtonText,
    this.secondaryButtonText,
    this.showChatButton = true,
    this.showMoreMenu = false,
    this.showPrimaryButton = true,
    this.isPrimaryButtonEnabled = true,
    this.isPrimaryButtonLoading = false,
    this.isSecondaryButtonLoading = false,
    this.isChatButtonLoading = false,
    this.moreMenuWidget,
    this.popupController,
    this.buttonAnimationController,
    this.buttonAnimation,
    this.useDefaultChatFunctionality = true,
    this.primaryButtonFontSize = 13,
    this.secondaryButtonFontSize = 13,
    this.showRecurringIndicator = true,
    this.showRescheduledTime = false,
  });

  @override
  State<AppointmentCardWidget> createState() => _AppointmentCardWidgetState();
}

class _AppointmentCardWidgetState extends State<AppointmentCardWidget> {
  String _formatAddress() {
    final address = widget.appointment['appointment_address_id'];
    if (address != null) {
      String formatted =
          (address['street_address']?.toString() ?? '') +
          (address['appartment_no']?.toString() != null
              ? ' ' + address['appartment_no'].toString()
              : '') +
          ', ' +
          (address['city']?.toString() ?? '') +
          ', ' +
          (address['state']?.toString() ?? '');
      return formatted.trim().replaceAll(RegExp(r'^, |, ,'), '');
    }
    return widget.appointment['location'] ?? 'No address';
  }

  String _formatDate() {
    return widget.appointment['appointment_start_date'] != null
        ? DateFormat('MMM d, yyyy').format(
          DateTime.parse(
            widget.appointment['appointment_start_date'],
          ).toLocal(),
        )
        : '';
  }

  String _formatTime() {
    return widget.appointment['appointment_start_date'] != null &&
            widget.appointment['appointment_end_date'] != null
        ? "${DateFormat('h:mm a').format(DateTime.parse(widget.appointment['appointment_start_date']).toLocal())} - ${DateFormat('h:mm a').format(DateTime.parse(widget.appointment['appointment_end_date']).toLocal())}"
        : '';
  }

  String _getSitterName() {
    // Determine current user type from the UserTypeBloc.
    // If the user is a plant sitter, we want to show the plant parent's name.
    // Otherwise (plant parent), we show the plant sitter's name.

    final bool isPlantSitter = context.read<UserTypeBloc>().state.isPlantSitter;

    if (isPlantSitter) {
      // For sitter view – display plant parent's name if available.
      if (widget.appointment['plant_parent'] != null) {
        return "${widget.appointment['plant_parent']['first_name']} ${widget.appointment['plant_parent']['last_name']}";
      }
    } else {
      // For parent view – display plant sitter's name if available.
      if (widget.appointment['plant_sitter'] != null) {
        return "${widget.appointment['plant_sitter']['first_name']} ${widget.appointment['plant_sitter']['last_name']}";
      }
    }

    // Fallbacks
    if (widget.appointment['sitterName'] != null) {
      return widget.appointment['sitterName'];
    }
    return '';
  }

  String _getAppointmentNumber() {
    if (widget.appointment['appointment_no'] != null) {
      return 'Appt. # ${widget.appointment['appointment_no']}';
    }

    final dynamic id = widget.appointment['_id'];
    if (id is String && id.isNotEmpty) {
      final int startIndex = id.length >= 10 ? id.length - 10 : 0;
      return 'Appt. # ${id.substring(startIndex)}';
    }

    return 'Appt. #';
  }

  bool _isRecurringAppointment() {
    return widget.appointment['is_recurring'] == true;
  }

  void _handleChatButtonPressed() {
    if (widget.useDefaultChatFunctionality == false) {
      widget.onChatButtonPressed?.call();
      return;
    }

    final bool isPlantSitter = context.read<UserTypeBloc>().state.isPlantSitter;

    final String receiverFirstName =
        isPlantSitter
            ? widget.appointment['plant_parent']['first_name']
            : widget.appointment['plant_sitter']['first_name'];
    final String receiverLastName =
        isPlantSitter
            ? widget.appointment['plant_parent']['last_name']
            : widget.appointment['plant_sitter']['last_name'];
    final String receiverId =
        isPlantSitter
            ? widget.appointment['plant_parent']['_id']
            : widget.appointment['plant_sitter']['_id'];
    final String appointmentId = widget.appointment['_id'];
    final String appointmentSlotId =
        widget.appointment['appointment_slots']["_id"];

    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => ChatScreen(
              receiverFirstName: receiverFirstName,
              receiverLastName: receiverLastName,
              receiverId: receiverId,
              appointmentId: appointmentId,
              appointmentSlotId: appointmentSlotId,
            ),
      ),
    );
  }

  Widget _getProfileImageWidget() {
    final isPlantSitter = context.read<UserTypeBloc>().state.isPlantSitter;
    final otherUser =
        isPlantSitter
            ? widget.appointment['plant_parent']
            : widget.appointment['plant_sitter'];
    final profileImage = otherUser?['profile_image'] as String?;
    final imageUrl =
        profileImage != null && profileImage.isNotEmpty
            ? apiBaseUrl.replaceFirst('/api', '') + profileImage
            : null;
    if (imageUrl != null) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder:
            (context, error, stackTrace) =>
                Image.asset('assets/images/profile.png', fit: BoxFit.cover),
      );
    }
    return Image.asset('assets/images/profile.png', fit: BoxFit.cover);
  }

  Widget _buildDateWidget() {
    final slots = widget.appointment['appointment_slots'];
    final bool hasReschedule =
        slots != null && slots['rescheduled_start_date'] != null;

    final dateStyle = TextStyle(
      fontSize: 14,
      fontFamily: 'Outfit-Medium',
      color: Colors.black87,
      height: 1.2,
    );

    if (hasReschedule && widget.showRescheduledTime) {
      final originalDate =
          DateTime.parse(slots['appointment_start_date']).toLocal();
      final newDate = DateTime.parse(slots['rescheduled_start_date']).toLocal();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateFormat('MMM d, yyyy').format(originalDate),
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Outfit',
              color: Colors.grey,
              decoration: TextDecoration.lineThrough,
              decorationColor: Colors.red,
              decorationThickness: 2,
            ),
          ),
          Text(
            DateFormat('MMM d, yyyy').format(newDate),
            style: TextStyle(
              fontSize: 13,
              fontFamily: 'Outfit-SemiBold',
              color: Colors.green[700],
            ),
          ),
        ],
      );
    } else {
      return Text(
        _formatDate(),
        style: dateStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
  }

  Widget _buildTimeWidget() {
    final slots = widget.appointment['appointment_slots'];
    final bool hasReschedule =
        slots != null &&
        slots['rescheduled_start_date'] != null &&
        slots['rescheduled_end_date'] != null;

    final timeStyle = TextStyle(
      fontSize: 14,
      color: Colors.black87,
      fontFamily: 'Outfit',
      height: 1.2,
    );

    if (hasReschedule && widget.showRescheduledTime) {
      final originalStart =
          DateTime.parse(slots['appointment_start_date']).toLocal();
      final originalEnd =
          DateTime.parse(slots['appointment_end_date']).toLocal();
      final newStart =
          DateTime.parse(slots['rescheduled_start_date']).toLocal();
      final newEnd = DateTime.parse(slots['rescheduled_end_date']).toLocal();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${DateFormat('h:mm a').format(originalStart)} - ${DateFormat('h:mm a').format(originalEnd)}",
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Outfit',
              color: Colors.grey,
              decoration: TextDecoration.lineThrough,
              decorationColor: Colors.red,
              decorationThickness: 2,
            ),
          ),
          Text(
            "${DateFormat('h:mm a').format(newStart)} - ${DateFormat('h:mm a').format(newEnd)}",
            style: TextStyle(
              fontSize: 13,
              fontFamily: 'Outfit-SemiBold',
              color: Colors.green[700],
            ),
          ),
        ],
      );
    } else {
      return Text(
        _formatTime(),
        style: timeStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.015),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header section
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: screenWidth * 0.12,
                  height: screenWidth * 0.12,
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(shape: BoxShape.circle),
                  child: _getProfileImageWidget(),
                ),
                SizedBox(width: screenWidth * 0.03),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getSitterName(),
                        style: TextStyle(
                          fontSize: 17,
                          fontFamily: 'Outfit-Bold',
                          color: Colors.black87,
                          height: 1.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            _getAppointmentNumber(),
                            style: TextStyle(
                              fontSize: 13,
                              fontFamily: 'Outfit',
                              color: Colors.grey[600],
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (widget.showRecurringIndicator &&
                              _isRecurringAppointment()) ...[
                            SizedBox(width: 6),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.darkGreen.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.darkGreen.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.repeat,
                                    size: 10,
                                    color: AppColors.darkGreen,
                                  ),
                                  SizedBox(width: 2),
                                  Text(
                                    'Recurring',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontFamily: 'Outfit-SemiBold',
                                      color: AppColors.darkGreen,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (widget.statusText != null) ...[
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color:
                              widget.statusBackgroundColor ??
                              Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color:
                                widget.statusBorderColor ?? Colors.transparent,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          widget.statusText!,
                          style: TextStyle(
                            fontSize: 10,
                            fontFamily: 'Outfit-SemiBold',
                            color: widget.statusColor ?? Colors.transparent,
                            height: 1.2,
                          ),
                        ),
                      ),
                      SizedBox(height: 6),
                    ],
                    if (widget.showMoreMenu &&
                        widget.moreMenuWidget != null) ...[
                      CustomPopupMenu(
                        controller:
                            widget.popupController ??
                            CustomPopupMenuController(),
                        menuBuilder: () => widget.moreMenuWidget!,
                        pressType: PressType.singleClick,
                        verticalMargin: 10,
                        horizontalMargin: 10,
                        position: PreferredPosition.bottom,
                        arrowColor: Colors.transparent,
                        showArrow: false,
                        menuOnChange: (bool isShow) {
                          if (widget.buttonAnimationController != null) {
                            if (isShow) {
                              widget.buttonAnimationController!.forward();
                            } else {
                              widget.buttonAnimationController!.reverse();
                            }
                          }
                        },
                        child: Material(
                          color: Colors.transparent,
                          child:
                              widget.buttonAnimation != null
                                  ? AnimatedBuilder(
                                    animation: widget.buttonAnimation!,
                                    builder: (context, child) {
                                      return Transform.scale(
                                        scale: widget.buttonAnimation!.value,
                                        child: _buildMoreButton(),
                                      );
                                    },
                                  )
                                  : _buildMoreButton(),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),

            SizedBox(height: screenHeight * 0.015),

            // Location info
            Row(
              children: [
                Icon(
                  Icons.location_on_rounded,
                  color: AppColors.darkGreen,
                  size: 18,
                ),
                SizedBox(width: screenWidth * 0.02),
                Expanded(
                  child: Text(
                    _formatAddress(),
                    style: TextStyle(
                      fontSize: 15,
                      fontFamily: 'Outfit',
                      color: Colors.black87,
                      height: 1.3,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            SizedBox(height: screenHeight * 0.01),

            // Date and time info
            Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  color: AppColors.darkGreen,
                  size: 18,
                ),
                SizedBox(width: screenWidth * 0.02),
                Flexible(child: _buildDateWidget()),
                SizedBox(width: screenWidth * 0.02),
                Container(
                  width: 3,
                  height: 3,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: screenWidth * 0.02),
                Flexible(child: _buildTimeWidget()),
              ],
            ),

            if (widget.showPrimaryButton ||
                widget.secondaryButtonText != null ||
                widget.showChatButton) ...[
              SizedBox(height: screenHeight * 0.015),
              Divider(height: 1, color: Colors.grey[200]),
              SizedBox(height: screenHeight * 0.012),
            ],

            // Action buttons
            if (widget.showPrimaryButton ||
                widget.secondaryButtonText != null ||
                widget.showChatButton)
              Row(
                children: [
                  if (widget.showPrimaryButton) ...[
                    Expanded(
                      child: Container(
                        height: screenHeight * 0.045,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                widget.isPrimaryButtonLoading
                                    ? AppColors.primaryButton.withOpacity(0.7)
                                    : widget.isPrimaryButtonEnabled
                                    ? AppColors.primaryButton
                                    : Colors.grey[300],
                            foregroundColor:
                                widget.isPrimaryButtonEnabled
                                    ? Colors.white
                                    : Colors.grey[600],
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed:
                              widget.isPrimaryButtonLoading
                                  ? null
                                  : widget.onPrimaryButtonPressed,
                          child:
                              widget.isPrimaryButtonLoading
                                  ? SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                  : Text(
                                    widget.primaryButtonText,
                                    style: TextStyle(
                                      fontSize: widget.primaryButtonFontSize,
                                      fontFamily: 'Outfit-SemiBold',
                                      height: 1.2,
                                    ),
                                  ),
                        ),
                      ),
                    ),
                  ],
                  if (widget.secondaryButtonText != null) ...[
                    if (widget.showPrimaryButton) SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        height: screenHeight * 0.045,
                        child: OutlinedButton(
                          onPressed:
                              widget.isSecondaryButtonLoading
                                  ? null
                                  : widget.onSecondaryButtonPressed,
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color:
                                  widget.isSecondaryButtonLoading
                                      ? AppColors.darkGreen.withOpacity(0.5)
                                      : AppColors.darkGreen,
                              width: 1.2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child:
                              widget.isSecondaryButtonLoading
                                  ? SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.darkGreen,
                                      ),
                                    ),
                                  )
                                  : Text(
                                    widget.secondaryButtonText!,
                                    style: TextStyle(
                                      fontSize: widget.secondaryButtonFontSize,
                                      fontFamily: 'Outfit-SemiBold',
                                      color:
                                          widget.isSecondaryButtonLoading
                                              ? AppColors.darkGreen.withOpacity(
                                                0.5,
                                              )
                                              : AppColors.darkGreen,
                                      height: 1.2,
                                    ),
                                  ),
                        ),
                      ),
                    ),
                  ],
                  if (widget.showChatButton) ...[
                    if (widget.showPrimaryButton ||
                        widget.secondaryButtonText != null)
                      SizedBox(width: 8),
                    Container(
                      width: screenHeight * 0.045,
                      height: screenHeight * 0.045,
                      decoration: BoxDecoration(
                        color:
                            widget.isChatButtonLoading
                                ? AppColors.darkGreen.withOpacity(0.05)
                                : AppColors.darkGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed:
                            widget.isChatButtonLoading
                                ? null
                                : _handleChatButtonPressed,
                        icon:
                            widget.isChatButtonLoading
                                ? SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      AppColors.darkGreen,
                                    ),
                                  ),
                                )
                                : SvgPicture.asset(
                                  'assets/icons/chat.svg',
                                  color:
                                      widget.isChatButtonLoading
                                          ? AppColors.darkGreen.withOpacity(0.5)
                                          : AppColors.darkGreen,
                                  width: 18,
                                  height: 18,
                                ),
                      ),
                    ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoreButton() {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => widget.popupController?.showMenu(),
      child: Container(
        padding: EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.grey[50],
          border: Border.all(color: Colors.grey[200]!, width: 1),
        ),
        child: Icon(Icons.more_vert_rounded, color: Colors.grey[700], size: 16),
      ),
    );
  }
}
