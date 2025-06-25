import 'package:flutter/material.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/sitter-profile-info.dart';

/// A thin wrapper that renders the common profile-information screen for
/// plant parents while re-using the modern, unified UI implemented in
/// `SitterProfileInfo`. It keeps the original `ParentProfileInfo` API so
/// that the rest of the codebase does not need to change.
class ParentProfileInfo extends StatelessWidget {
  const ParentProfileInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return const SitterProfileInfo();
  }
}
