import 'package:flutter/material.dart';

import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_theme.dart';

/// Gagang visual untuk bottom sheet. Satu implementasi bersama supaya semua
/// sheet punya affordance yang sama (PRD §7.5, §7.1 - tanpa bayangan/gradien).
class SheetDragHandle extends StatelessWidget {
  const SheetDragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Semantics(
      excludeSemantics: true,
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: colors.outline,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
    );
  }
}
