import 'package:flutter/material.dart';

/// A widget that builds pages lazily only when they're first accessed
class LazyPageBuilder extends StatefulWidget {
  final Widget Function() builder;
  final bool isActive;

  const LazyPageBuilder({
    Key? key,
    required this.builder,
    required this.isActive,
  }) : super(key: key);

  @override
  State<LazyPageBuilder> createState() => _LazyPageBuilderState();
}

class _LazyPageBuilderState extends State<LazyPageBuilder> {
  Widget? _cachedPage;
  bool _hasBeenActive = false;

  @override
  Widget build(BuildContext context) {
    // Only build the page if it's currently active or has been active before
    if (widget.isActive || _hasBeenActive) {
      if (!_hasBeenActive) {
        _hasBeenActive = true;
      }

      _cachedPage ??= widget.builder();
      return _cachedPage!;
    }

    // Return an empty container for inactive pages that haven't been built yet
    return Container();
  }
}
