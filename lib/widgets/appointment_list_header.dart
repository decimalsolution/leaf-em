import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

/// Compact header widget extracted from `appointment_list_screen.dart`. It
/// displays the appointment count, search bar, quick-action buttons and the
/// advanced filter panel.
class AppointmentListHeader extends StatelessWidget {
  // Data / state passed down from the parent screen.
  final int appointmentCount;
  final String userType;
  final bool showSearchBar;
  final bool showAdvancedFilters;
  final TextEditingController searchController;
  final String searchQuery;
  final VoidCallback onToggleSearchBar;
  final VoidCallback onToggleAdvancedFilters;
  final ValueChanged<String> onSearchQueryChanged;
  final String sortBy; // "date" | "distance"
  final bool sortAscending;
  final void Function(String sortBy, bool ascending) onSortChanged;
  final bool groupRecurring;
  final VoidCallback onToggleGroupRecurring;

  // Date range filter parameters
  final bool showDateRangeFilter;
  final bool isDateRangePickerVisible;
  final bool hasSelectedDateRange;
  final String dateRangeText;
  final DateRangePickerController datePickerController;
  final VoidCallback onToggleDateRangePicker;
  final void Function(PickerDateRange) onDateRangeChanged;
  final VoidCallback onApplyDateFilter;
  final VoidCallback onClearDateFilter;

  const AppointmentListHeader({
    super.key,
    required this.appointmentCount,
    required this.userType,
    required this.showSearchBar,
    required this.showAdvancedFilters,
    required this.searchController,
    required this.searchQuery,
    required this.onToggleSearchBar,
    required this.onToggleAdvancedFilters,
    required this.onSearchQueryChanged,
    required this.sortBy,
    required this.sortAscending,
    required this.onSortChanged,
    required this.groupRecurring,
    required this.onToggleGroupRecurring,
    required this.showDateRangeFilter,
    required this.isDateRangePickerVisible,
    required this.hasSelectedDateRange,
    required this.dateRangeText,
    required this.datePickerController,
    required this.onToggleDateRangePicker,
    required this.onDateRangeChanged,
    required this.onApplyDateFilter,
    required this.onClearDateFilter,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.03,
        vertical: screenHeight * 0.005, // Reduced from 0.01
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16), // Reduced from 20
            child: Column(
              children: [
                _buildTopRow(),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  height: showSearchBar ? 56 : 0, // Reduced from 64
                  child:
                      showSearchBar
                          ? _buildSearchBar()
                          : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
            height: showAdvancedFilters ? null : 0,
            child:
                showAdvancedFilters
                    ? _buildAdvancedFilters()
                    : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Sub-widgets
  // ---------------------------------------------------------------------------

  Widget _buildTopRow() {
    return Row(
      children: [
        Expanded(child: _buildCountSection()),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              _quickAction(
                icon: Icons.search_rounded,
                isActive: showSearchBar,
                onPressed: onToggleSearchBar,
              ),
              _quickAction(
                icon: Icons.tune_rounded,
                isActive: showAdvancedFilters,
                onPressed: onToggleAdvancedFilters,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCountSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.darkGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$appointmentCount',
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'appointment${appointmentCount == 1 ? '' : 's'}',
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Outfit-Bold',
                color: AppColors.darkGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (appointmentCount > 0)
          Row(
            children: [
              Icon(
                searchQuery.isNotEmpty ? Icons.filter_alt : Icons.list_alt,
                size: 14,
                color: Colors.grey[600],
              ),
              const SizedBox(width: 4),
              Text(
                searchQuery.isNotEmpty
                    ? 'Filtered results'
                    : 'All appointments',
                style: TextStyle(
                  fontSize: 13,
                  fontFamily: 'Outfit-Regular',
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _quickAction({
    required IconData icon,
    required bool isActive,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 40,
      height: 40,
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: isActive ? AppColors.darkGreen : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: IconButton(
        icon: Icon(
          icon,
          size: 20,
          color: isActive ? Colors.white : AppColors.darkGreen.withOpacity(0.7),
        ),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.only(top: 12), // Reduced from 16
      height: 48, // Reduced from 52
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              searchQuery.isNotEmpty
                  ? AppColors.darkGreen.withOpacity(0.3)
                  : Colors.grey[300]!,
        ),
      ),
      child: Center(
        child: TextField(
          controller: searchController,
          onChanged: onSearchQueryChanged,
          textAlignVertical: TextAlignVertical.center,
          style: TextStyle(
            fontFamily: 'Outfit-Medium',
            fontSize: 15, // Reduced from 16
            color: Colors.black,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText:
                userType == 'plant_parent'
                    ? 'Search # or sitter name'
                    : 'Search # or parent name',
            hintStyle: TextStyle(
              fontFamily: 'Outfit-Regular',
              color: Colors.grey[500],
              fontSize: 15, // Reduced from 16
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: AppColors.darkGreen.withOpacity(0.7),
              size: 20, // Reduced from 22
            ),
            suffixIcon:
                searchQuery.isNotEmpty
                    ? IconButton(
                      icon: const Icon(
                        Icons.clear_rounded,
                        size: 20,
                      ), // Reduced from 22
                      color: Colors.grey[600],
                      onPressed: () {
                        searchController.clear();
                        onSearchQueryChanged('');
                      },
                    )
                    : null,
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            isDense: true,
          ),
        ),
      ),
    );
  }

  Widget _buildAdvancedFilters() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(Icons.tune_rounded, size: 16, color: AppColors.darkGreen),
              const SizedBox(width: 6),
              Text(
                'Advanced Filters',
                style: TextStyle(
                  fontSize: 15,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Horizontal Scrolling Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Sort Filter Chip
                _buildFilterChip(
                  label: sortAscending ? 'Date ↑' : 'Date ↓',
                  icon: Icons.sort_rounded,
                  isActive: true,
                  onTap: () => onSortChanged(sortBy, !sortAscending),
                ),
                const SizedBox(width: 8),

                // Date Range Filter Chip
                if (showDateRangeFilter) ...[
                  _buildFilterChip(
                    label: hasSelectedDateRange ? dateRangeText : 'Date Range',
                    icon: Icons.calendar_today_outlined,
                    isActive: hasSelectedDateRange,
                    onTap: () => _showDateRangeDialog(),
                  ),
                  const SizedBox(width: 8),
                ],

                // Group Recurring Filter Chip
                _buildFilterChip(
                  label: 'Group Recurring',
                  icon: Icons.layers_rounded,
                  isActive: groupRecurring,
                  onTap: onToggleGroupRecurring,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.darkGreen : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color:
                isActive
                    ? AppColors.darkGreen
                    : AppColors.darkGreen.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkGreen.withOpacity(isActive ? 0.15 : 0.06),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isActive ? Colors.white : AppColors.darkGreen,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontFamily: 'Outfit-SemiBold',
                color: isActive ? Colors.white : AppColors.darkGreen,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _showDateRangeDialog() {
    // This will be handled by the parent widget through a callback
    onToggleDateRangePicker();
  }
}
