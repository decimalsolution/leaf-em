# AppointmentListScreen - Reusable Component Usage Guide

This documentation explains how to use the reusable `AppointmentListScreen` component to replace your multiple appointment listing screens with a single, configurable component.

## Overview

Instead of having separate files like:

- `requested-appointmnets.dart`
- `pending-appointments.dart`
- `completed-appointmnet.dart`
- `cancelled-appointment.dart`

You can now use a single `AppointmentListScreen` component with different configurations.

## Component Structure

### Main Components

1. **`AppointmentListScreen`** - The main reusable screen component
2. **`AppointmentListConfig`** - Configuration class for the screen
3. **`EmptyStateConfig`** - Configuration for empty state display
4. **`AppointmentPopupMenus`** - Helper class for reusable popup menus

## How to Use

### Step 1: Basic Implementation

Replace your existing appointment screen with:

```dart
import 'package:leaf_em/widgets/appointment_list_screen.dart';

class RequestedAppointment extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppointmentListScreen(
      config: AppointmentListConfig(
        // Configuration parameters here
      ),
    );
  }
}
```

### Step 2: Configuration Parameters

#### Required Parameters

- **`title`**: AppBar title text
- **`userType`**: 'plant_parent' or 'plant_sitter'
- **`appointmentSlotStatus`**: 'requested', 'confirmed', 'completed', 'cancelled', etc.
- **`statusText`**: Text to display on appointment cards
- **`primaryButtonText`**: Text for the primary action button
- **`onPrimaryButtonPressed`**: Callback for primary button
- **`emptyStateConfig`**: Configuration for empty state

#### Optional Parameters

- **`appointmentApprovalStatus`**: Additional filter for appointments
- **`statusColor`**: Color for status text
- **`statusBackgroundColor`**: Background color for status badge
- **`statusBorderColor`**: Border color for status badge
- **`secondaryButtonText`**: Text for secondary button
- **`onSecondaryButtonPressed`**: Callback for secondary button
- **`showChatButton`**: Whether to show chat button (default: true)
- **`showMoreMenu`**: Whether to show more options menu (default: false)
- **`isPrimaryButtonEnabled`**: Whether primary button is enabled (default: true)
- **`moreMenuBuilder`**: Function to build custom popup menu

### Step 3: Example Configurations

#### Requested Appointments

```dart
AppointmentListConfig(
  title: 'Requested Appointment',
  userType: 'plant_parent',
  appointmentSlotStatus: 'requested',
  appointmentApprovalStatus: 'pending',
  statusText: 'Pending',
  statusColor: Color(0xFFE67E22),
  statusBackgroundColor: Color(0xFFFFF4E6),
  statusBorderColor: Color(0xFFFFB020).withOpacity(0.4),
  primaryButtonText: 'Make Payment',
  secondaryButtonText: 'View Details',
  showChatButton: true,
  showMoreMenu: true,
  onPrimaryButtonPressed: (appointment) {
    // Handle payment navigation
  },
  onSecondaryButtonPressed: (appointment) {
    // Handle view details navigation
  },
  emptyStateConfig: EmptyStateConfig(
    title: "No Appointments Yet",
    subtitle: "Your requested appointments will appear here.",
    imageAsset: 'assets/images/plant.png',
    buttonText: 'FIND A SITTER',
    buttonIconAsset: 'assets/icons/plant.svg',
    onButtonPressed: () {
      // Navigate to booking screen
    },
    infoText: "Need help? Contact our support team",
    infoIcon: Icons.info_outline,
  ),
)
```

#### Cancelled Appointments

```dart
AppointmentListConfig(
  title: 'Cancelled Appointments',
  userType: 'plant_parent',
  appointmentSlotStatus: 'cancelled',
  statusText: 'CANCELLED',
  statusColor: AppColors.cream,
  statusBackgroundColor: AppColors.coral,
  primaryButtonText: 'BOOK AGAIN',
  showChatButton: false,
  showMoreMenu: false,
  onPrimaryButtonPressed: (appointment) {
    // Navigate to booking with same sitter
  },
  emptyStateConfig: EmptyStateConfig(
    // Empty state configuration
  ),
)
```

#### Completed Appointments

```dart
AppointmentListConfig(
  title: 'Completed Appointment',
  userType: 'plant_parent',
  appointmentSlotStatus: 'completed',
  statusText: 'COMPLETED',
  statusColor: AppColors.darkGreen,
  statusBackgroundColor: Colors.green[100],
  primaryButtonText: 'Review & Tip',
  secondaryButtonText: 'Book Again',
  showMoreMenu: true,
  moreMenuBuilder: (appointmentId, index) {
    return AppointmentPopupMenus.buildCompletedAppointmentMenu(
      context: context,
      appointmentId: appointmentId,
      controller: CustomPopupMenuController(),
    );
  },
  onPrimaryButtonPressed: (appointment) {
    // Navigate to review screen
  },
  onSecondaryButtonPressed: (appointment) {
    // Navigate to booking screen
  },
  emptyStateConfig: EmptyStateConfig(
    // Empty state configuration
  ),
)
```

## Custom Popup Menus

Use the `AppointmentPopupMenus` helper class for common popup menu patterns:

### Cancel Appointment Menu

```dart
moreMenuBuilder: (appointmentId, index) {
  return AppointmentPopupMenus.buildCancelAppointmentMenu(
    context: context,
    appointmentId: appointmentId,
    index: index,
    controllers: controllers, // List of CustomPopupMenuController
    onAppointmentCancelled: () {
      // Refresh appointment list
    },
  );
}
```

### Completed Appointment Menu

```dart
moreMenuBuilder: (appointmentId, index) {
  return AppointmentPopupMenus.buildCompletedAppointmentMenu(
    context: context,
    appointmentId: appointmentId,
    controller: controller, // CustomPopupMenuController
  );
}
```

## Migration Steps

1. **Identify screens to replace** - List all appointment listing screens
2. **Create configurations** - Define `AppointmentListConfig` for each screen type
3. **Replace screen implementations** - Replace StatefulWidget with StatelessWidget using `AppointmentListScreen`
4. **Test functionality** - Ensure all buttons, navigation, and data loading work correctly
5. **Clean up** - Remove old screen files and unused code

## Benefits

- **Code Reusability**: Single component handles all appointment list scenarios
- **Consistency**: Uniform UI/UX across all appointment screens
- **Maintainability**: Changes to list behavior only need to be made in one place
- **Flexibility**: Easy to add new appointment types with different configurations
- **Reduced Duplication**: Eliminates repeated code patterns

## Advanced Usage

### Custom Status Logic

```dart
onPrimaryButtonPressed: (appointment) {
  final status = appointment['appointment_slots']['approval_status'];
  if (status == 'pending') {
    // Handle pending state
  } else if (status == 'accepted') {
    // Handle accepted state
  }
}
```

### Conditional Button States

```dart
isPrimaryButtonEnabled: false, // Will be overridden in component based on logic
```

### Custom Empty States for Sitters

```dart
emptyStateConfig: EmptyStateConfig(
  // ... other config
  isSitterEmptyState: true, // Uses EmptyStateSitter widget
)
```

## Notes

- The component automatically handles loading states, error states, and pagination
- Controllers for popup menus need to be managed at the component level
- The component includes built-in animation controllers for button interactions
- All navigation callbacks receive the full appointment object for flexibility
