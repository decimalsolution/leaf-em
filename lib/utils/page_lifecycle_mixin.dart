import 'package:flutter/material.dart';

/// Mixin to manage page lifecycle for optimization
/// Pages can use this to pause/resume API calls when they become inactive/active
mixin PageLifecycleMixin<T extends StatefulWidget> on State<T> {
  bool _isPageActive = false;
  bool get isPageActive => _isPageActive;

  /// Override this method to handle when the page becomes active
  void onPageActive() {}

  /// Override this method to handle when the page becomes inactive
  void onPageInactive() {}

  /// Call this method when the page becomes visible
  void setPageActive(bool active) {
    if (_isPageActive != active) {
      _isPageActive = active;
      if (active) {
        onPageActive();
      } else {
        onPageInactive();
      }
    }
  }

  /// Override this method to determine if API calls should be made
  bool shouldMakeApiCalls() {
    return _isPageActive && mounted;
  }

  @override
  void initState() {
    super.initState();
    // Page is active by default when first created
    _isPageActive = true;
  }
}
