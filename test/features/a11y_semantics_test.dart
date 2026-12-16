import 'dart:ui' show SemanticsAction;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/home/presentation/widgets/app_nav_bar.dart';
import 'package:cekgizi/shared/widgets/segment_control.dart';

/// Regresi P0: `Semantics(excludeSemantics: true)` membuang aksi ketuk milik
/// InkWell di dalamnya. Node semantik harus tetap punya aksi `tap`.
void main() {
  testWidgets('item navigasi mengekspos aksi ketuk', (tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          bottomNavigationBar: AppNavBar(
            currentIndex: 0,
            onSelected: (_) {},
          ),
        ),
      ),
    );

    final node = tester.getSemantics(
      find.bySemanticsLabel(AppStrings.navHome),
    );
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  testWidgets('segmen kontrol mengekspos aksi ketuk', (tester) async {
    final handle = tester.ensureSemantics();

    String selected = 'a';
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SegmentControl<String>(
              selected: selected,
              onChanged: (value) => setState(() => selected = value),
              options: const [
                SegmentOption(
                  value: 'a',
                  label: 'Satu',
                  semanticLabel: 'Pilihan satu',
                ),
                SegmentOption(
                  value: 'b',
                  label: 'Dua',
                  semanticLabel: 'Pilihan dua',
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final node = tester.getSemantics(
      find.bySemanticsLabel('Pilihan satu'),
    );
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });
}
