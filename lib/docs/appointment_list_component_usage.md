# Appointment List Component Usage

This document explains how to use the appointment list components in the Leafem Flutter app.

## AppointmentListHeader

The `AppointmentListHeader` widget provides a compact header with appointment count, search functionality, sorting options, and filtering capabilities including date range filtering.

### Required Parameters

```dart
AppointmentListHeader(
  // Basic display
  appointmentCount: 25,
  userType: 'plant_parent', // or 'plant_sitter'

  // Search functionality
  showSearchBar: false,
  searchController: _searchController,
  searchQuery: '',
  onToggleSearchBar: () => setState(() => showSearch = !showSearch),
  onSearchQueryChanged: (query) => setState(() => searchQuery = query),

  // Advanced filters
  showAdvancedFilters: false,
  onToggleAdvancedFilters: () => setState(() => showFilters = !showFilters),

  // Sorting
  sortBy: 'date',
  sortAscending: true,
  onSortChanged: (sortBy, ascending) {
    setState(() {
      this.sortBy = sortBy;
      this.sortAscending = ascending;
    });
  },

  // Recurring appointments grouping
  groupRecurring: false,
  onToggleGroupRecurring: () => setState(() => groupRecurring = !groupRecurring),

  // Date range filtering (NEW)
  showDateRangeFilter: true,
  isDateRangePickerVisible: false,
  hasSelectedDateRange: false,
  dateRangeText: 'Select date range',
  datePickerController: DateRangePickerController(),
  onToggleDateRangePicker: () => setState(() =>
    isDateRangePickerVisible = !isDateRangePickerVisible),
  onDateRangeChanged: (PickerDateRange range) {
    if (range.startDate != null && range.endDate != null) {
      final formatter = DateFormat('MMM d');
      final startText = formatter.format(range.startDate!);
      final endText = formatter.format(range.endDate!);
      final yearText = DateFormat(', yyyy').format(range.endDate!);

      setState(() {
        dateRangeText = '$startText - $endText$yearText';
        selectedDateRange = DateTimeRange(
          start: range.startDate!,
          end: range.endDate!,
        );
        hasSelectedDateRange = true;
      });
    }
  },
  onApplyDateFilter: () {
    setState(() => isDateRangePickerVisible = false);
    // Apply the date filter to your appointment list
    _filterAppointmentsByDateRange();
  },
  onClearDateFilter: () {
    setState(() {
      hasSelectedDateRange = false;
      dateRangeText = 'Select date range';
      isDateRangePickerVisible = false;
    });
    // Clear the date filter
    _clearDateRangeFilter();
  },
)
```

### State Management Example

```dart
class _AppointmentScreenState extends State<AppointmentScreen> {
  // Search state
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showSearchBar = false;

  // Filter state
  bool _showAdvancedFilters = false;
  String _sortBy = 'date';
  bool _sortAscending = true;
  bool _groupRecurring = false;

  // Date range filter state
  bool _showDateRangeFilter = true;
  bool _isDateRangePickerVisible = false;
  bool _hasSelectedDateRange = false;
  String _dateRangeText = 'Select date range';
  final DateRangePickerController _datePickerController = DateRangePickerController();
  DateTimeRange? _selectedDateRange;

  void _filterAppointmentsByDateRange() {
    if (_selectedDateRange != null) {
      // Filter appointments by the selected date range
      final filteredAppointments = appointments.where((appointment) {
        final appointmentDate = DateTime.tryParse(
          appointment['appointment_slots']?['date'] ?? ''
        );
        if (appointmentDate != null) {
          return appointmentDate.isAfter(_selectedDateRange!.start.subtract(Duration(days: 1))) &&
                 appointmentDate.isBefore(_selectedDateRange!.end.add(Duration(days: 1)));
        }
        return false;
      }).toList();

      setState(() {
        this.filteredAppointments = filteredAppointments;
      });
    }
  }

  void _clearDateRangeFilter() {
    setState(() {
      filteredAppointments = List.from(appointments);
      _selectedDateRange = null;
    });
  }
}
```

### Features

1. **Appointment Count Display**: Shows total number of appointments with visual badge
2. **Search Functionality**: Toggle search bar with real-time filtering
3. **Advanced Filters Panel**: Expandable panel with sorting and options
4. **Date Sorting**: Sort appointments by date (ascending/descending)
5. **Recurring Grouping**: Option to group recurring appointments
6. **Date Range Filtering**: Select custom date ranges to filter appointments
7. **Smooth Animations**: All panels use smooth expand/collapse animations

### Styling

The component uses the app's design system with:

- `AppColors.darkGreen` for primary elements
- `Outfit` font family variants
- Consistent border radius and shadows
- Responsive sizing based on screen dimensions

The date range picker follows the same styling as other date pickers in the app (wallet, payments) for consistency.

## Integration Notes

- Import `intl` package for date formatting
- Import `syncfusion_flutter_datepicker` for the date picker component
- The component is stateless - all state management is handled by the parent
- Callbacks are provided for all interactive elements
- The date range filter can be conditionally shown using `showDateRangeFilter`
