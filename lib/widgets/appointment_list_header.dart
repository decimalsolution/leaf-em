import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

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
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.03,
        vertical: screenHeight * 0.01,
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
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildTopRow(),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  height: showSearchBar ? 64 : 0,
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
      margin: const EdgeInsets.only(top: 16),
      height: 52,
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
            fontSize: 16,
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
              fontSize: 16,
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: AppColors.darkGreen.withOpacity(0.7),
              size: 22,
            ),
            suffixIcon:
                searchQuery.isNotEmpty
                    ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 22),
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
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tune_rounded, size: 18, color: AppColors.darkGreen),
              const SizedBox(width: 8),
              Text(
                'Advanced Filters',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSortSelector(),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    'Options',
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Outfit-Medium',
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                  _buildToggleChip(
                    label: 'Group Recurring',
                    icon: Icons.layers_rounded,
                    isActive: groupRecurring,
                    onTap: onToggleGroupRecurring,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSortSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sort By',
          style: TextStyle(
            fontSize: 14,
            fontFamily: 'Outfit-Medium',
            color: AppColors.darkGreen,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildSortChip('Date', Icons.calendar_today_rounded, 'date'),
            _buildSortChip('Distance', Icons.location_on_rounded, 'distance'),
          ],
        ),
      ],
    );
  }

  Widget _buildSortChip(String label, IconData icon, String value) {
    final bool selected = sortBy == value;
    return GestureDetector(
      onTap:
          () =>
              selected
                  ? onSortChanged(value, !sortAscending)
                  : onSortChanged(value, false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.darkGreen : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.darkGreen : Colors.grey[300]!,
          ),
          boxShadow:
              selected
                  ? [
                    BoxShadow(
                      color: AppColors.darkGreen.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                  : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : AppColors.darkGreen,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontFamily: 'Outfit-Medium',
                color: selected ? Colors.white : AppColors.darkGreen,
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 4),
              Icon(
                sortAscending
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: Colors.white,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildToggleChip({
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
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? AppColors.darkGreen : Colors.grey[300]!,
          ),
          boxShadow:
              isActive
                  ? [
                    BoxShadow(
                      color: AppColors.darkGreen.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                  : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isActive ? Colors.white : AppColors.darkGreen,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-Medium',
                color: isActive ? Colors.white : AppColors.darkGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
