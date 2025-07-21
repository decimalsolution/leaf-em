import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:custom_pop_up_menu/custom_pop_up_menu.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user_type_bloc.dart';
import 'package:leaf_em/screens/chats/chatscreen.dart';
import 'package:leaf_em/widgets/appointment_card_widget.dart';
import 'package:leaf_em/utils/global_variables.dart';

class GroupedRecurringCard extends StatefulWidget {
  final List<Map<String, dynamic>> appointments;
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
  final bool showRescheduledTime;
  final VoidCallback? onExpandPressed;

  const GroupedRecurringCard({
    super.key,
    required this.appointments,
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
    this.primaryButtonFontSize = 14,
    this.secondaryButtonFontSize = 14,
    this.showRescheduledTime = false,
    this.onExpandPressed,
  });

  @override
  State<GroupedRecurringCard> createState() => _GroupedRecurringCardState();
}

class _GroupedRecurringCardState extends State<GroupedRecurringCard> {
  bool _isExpanded = false;

  Map<String, dynamic> get _primaryAppointment => widget.appointments.first;

  String _formatAddress() {
    final address = _primaryAppointment['appointment_address_id'];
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
    return _primaryAppointment['location'] ?? 'No address';
  }

  String _formatDateRange() {
    if (widget.appointments.isEmpty) return '';

    final dates =
        widget.appointments
            .map((appt) => appt['appointment_start_date'])
            .where((date) => date != null)
            .map((date) => DateTime.parse(date).toLocal())
            .toList()
          ..sort();

    if (dates.isEmpty) return '';

    final firstDate = dates.first;
    final lastDate = dates.last;

    if (firstDate.isAtSameMomentAs(lastDate)) {
      return DateFormat('MMM d, yyyy').format(firstDate);
    }

    return '${DateFormat('MMM d').format(firstDate)} - ${DateFormat('MMM d, yyyy').format(lastDate)}';
  }

  String _formatTime() {
    return _primaryAppointment['appointment_start_date'] != null &&
            _primaryAppointment['appointment_end_date'] != null
        ? "${DateFormat('h:mm a').format(DateTime.parse(_primaryAppointment['appointment_start_date']).toLocal())} - ${DateFormat('h:mm a').format(DateTime.parse(_primaryAppointment['appointment_end_date']).toLocal())}"
        : '';
  }

  String _getSitterName() {
    final bool isPlantSitter = context.read<UserTypeBloc>().state.isPlantSitter;

    if (isPlantSitter) {
      if (_primaryAppointment['plant_parent'] != null) {
        return "${_primaryAppointment['plant_parent']['first_name']} ${_primaryAppointment['plant_parent']['last_name']}";
      }
    } else {
      if (_primaryAppointment['plant_sitter'] != null) {
        return "${_primaryAppointment['plant_sitter']['first_name']} ${_primaryAppointment['plant_sitter']['last_name']}";
      }
    }

    if (_primaryAppointment['sitterName'] != null) {
      return _primaryAppointment['sitterName'];
    }
    return '';
  }

  String _getRecurringGroupId() {
    return _primaryAppointment['recurring_group_id'] ?? '';
  }

  void _handleChatButtonPressed() {
    if (widget.useDefaultChatFunctionality == false) {
      widget.onChatButtonPressed?.call();
      return;
    }

    final bool isPlantSitter = context.read<UserTypeBloc>().state.isPlantSitter;

    final String receiverFirstName =
        isPlantSitter
            ? _primaryAppointment['plant_parent']['first_name']
            : _primaryAppointment['plant_sitter']['first_name'];
    final String receiverLastName =
        isPlantSitter
            ? _primaryAppointment['plant_parent']['last_name']
            : _primaryAppointment['plant_sitter']['last_name'];
    final String receiverId =
        isPlantSitter
            ? _primaryAppointment['plant_parent']['_id']
            : _primaryAppointment['plant_sitter']['_id'];
    final String appointmentId = _primaryAppointment['_id'];
    final String appointmentSlotId =
        _primaryAppointment['appointment_slots']["_id"];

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

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  Widget _getProfileImageWidget() {
    final isPlantSitter = context.read<UserTypeBloc>().state.isPlantSitter;
    final otherUser =
        isPlantSitter
            ? _primaryAppointment['plant_parent']
            : _primaryAppointment['plant_sitter'];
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

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Stacked cards visual effect
        Stack(
          children: [
            // Background cards for stacking effect (show up to 3 layers)
            for (int i = 3; i >= 1; i--)
              if (widget.appointments.length > i)
                Container(
                  margin: EdgeInsets.only(
                    left: i * 8.0, // More pronounced horizontal offset
                    top: i * 4.0, // More pronounced vertical offset
                    right: i * 2.0, // Add right margin for better visual
                    bottom: screenHeight * 0.015,
                  ),
                  height: 140, // Slightly taller to show more of the stack
                  decoration: BoxDecoration(
                    color:
                        i == 3
                            ? Colors.grey[200]
                            : i == 2
                            ? Colors.grey[100]
                            : Colors.grey[50],
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.grey[300]!.withOpacity(0.5),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius:
                            (6 + (i * 2))
                                .toDouble(), // More shadow for deeper layers
                        offset: Offset(
                          2.0,
                          (3 + i).toDouble(),
                        ), // Offset shadow to create depth
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                ),
            // Main card
            Container(
              margin: EdgeInsets.only(bottom: screenHeight * 0.015),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.darkGreen.withOpacity(0.3),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                    spreadRadius: 1,
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 24,
                    offset: Offset(0, 12),
                    spreadRadius: 2,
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
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.darkGreen,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.repeat,
                                          size: 12,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          'Recurring (${widget.appointments.length})',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontFamily: 'Outfit-SemiBold',
                                            color: Colors.white,
                                            height: 1.2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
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
                                        widget.statusBorderColor ??
                                        Colors.transparent,
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  widget.statusText!,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontFamily: 'Outfit-SemiBold',
                                    color:
                                        widget.statusColor ??
                                        Colors.transparent,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                              SizedBox(height: 6),
                            ],
                            // Expand/Collapse button
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: _toggleExpanded,
                              child: Container(
                                padding: EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: AppColors.darkGreen.withOpacity(0.1),
                                  border: Border.all(
                                    color: AppColors.darkGreen.withOpacity(0.3),
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  _isExpanded
                                      ? Icons.expand_less
                                      : Icons.expand_more,
                                  color: AppColors.darkGreen,
                                  size: 16,
                                ),
                              ),
                            ),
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

                    // Date range and time info
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          color: AppColors.darkGreen,
                          size: 18,
                        ),
                        SizedBox(width: screenWidth * 0.02),
                        Flexible(
                          child: Text(
                            _formatDateRange(),
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: 'Outfit-Medium',
                              color: Colors.black87,
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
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
                        Flexible(
                          child: Text(
                            _formatTime(),
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                              fontFamily: 'Outfit',
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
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
                                        widget.isPrimaryButtonEnabled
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
                                  onPressed: widget.onPrimaryButtonPressed,
                                  child: Text(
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
                                  onPressed: widget.onSecondaryButtonPressed,
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: AppColors.darkGreen,
                                      width: 1.2,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: Text(
                                    widget.secondaryButtonText!,
                                    style: TextStyle(
                                      fontSize: widget.secondaryButtonFontSize,
                                      fontFamily: 'Outfit-SemiBold',
                                      color: AppColors.darkGreen,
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
                                color: AppColors.darkGreen.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                onPressed: _handleChatButtonPressed,
                                icon: SvgPicture.asset(
                                  'assets/icons/chat.svg',
                                  color: AppColors.darkGreen,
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
            ),
          ],
        ),
        // Expanded individual cards
        if (_isExpanded) ...[
          SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Individual Appointments (${widget.appointments.length})',
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Outfit-SemiBold',
                      color: AppColors.darkGreen,
                    ),
                  ),
                  SizedBox(height: 12),
                  ...widget.appointments.asMap().entries.map((entry) {
                    final index = entry.key;
                    final appointment = entry.value;
                    return IntrinsicHeight(
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom:
                              index < widget.appointments.length - 1 ? 8 : 0,
                        ),
                        child: AppointmentCardWidget(
                          appointment: appointment,
                          statusText: widget.statusText,
                          statusColor: widget.statusColor,
                          statusBackgroundColor: widget.statusBackgroundColor,
                          statusBorderColor: widget.statusBorderColor,
                          primaryButtonText: widget.primaryButtonText,
                          secondaryButtonText: widget.secondaryButtonText,
                          showChatButton: widget.showChatButton,
                          showMoreMenu: widget.showMoreMenu,
                          showPrimaryButton: widget.showPrimaryButton,
                          isPrimaryButtonEnabled: widget.isPrimaryButtonEnabled,
                          isPrimaryButtonLoading: widget.isPrimaryButtonLoading,
                          isSecondaryButtonLoading:
                              widget.isSecondaryButtonLoading,
                          isChatButtonLoading: widget.isChatButtonLoading,
                          moreMenuWidget: widget.moreMenuWidget,
                          popupController: widget.popupController,
                          buttonAnimationController:
                              widget.buttonAnimationController,
                          buttonAnimation: widget.buttonAnimation,
                          useDefaultChatFunctionality:
                              widget.useDefaultChatFunctionality,
                          primaryButtonFontSize: widget.primaryButtonFontSize,
                          secondaryButtonFontSize:
                              widget.secondaryButtonFontSize,
                          showRescheduledTime: widget.showRescheduledTime,
                          onPrimaryButtonPressed: widget.onPrimaryButtonPressed,
                          onSecondaryButtonPressed:
                              widget.onSecondaryButtonPressed,
                          onChatButtonPressed: widget.onChatButtonPressed,
                          showRecurringIndicator:
                              false, // Don't show recurring indicator on individual cards in expanded view
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
