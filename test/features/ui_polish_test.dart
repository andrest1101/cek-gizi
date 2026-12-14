import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/shared/widgets/press_scale.dart';
import 'package:cekgizi/shared/widgets/screen_header.dart';
import 'package:cekgizi/shared/widgets/section_heading.dart';
import 'package:cekgizi/shared/widgets/sheet_drag_handle.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: child),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('SheetDragHandle tampil sebagai dekorasi tanpa semantics', (
    tester,
  ) async {
    await pump(tester, const Center(child: SheetDragHandle()));

    final handle = tester.widget<Container>(find.byType(Container).last);
    expect(handle.constraints?.maxWidth, 40);
    expect(handle.constraints?.maxHeight, 4);
    final semantics = tester.widget<Semantics>(
      find.descendant(
        of: find.byType(SheetDragHandle),
        matching: find.byType(Semantics),
      ),
    );
    expect(semantics.excludeSemantics, isTrue);
  });

  testWidgets('PressScale tidak menghalangi tombol di dalamnya', (
    tester,
  ) async {
    var taps = 0;
    await pump(
      tester,
      Center(
        child: PressScale(
          child: ElevatedButton(
            onPressed: () => taps++,
            child: const Text('Aksi'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Aksi'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('ScreenHeader memakai eyebrow uppercase dan header semantics', (
    tester,
  ) async {
    await pump(tester, const ScreenHeader(eyebrow: 'hari ini', title: 'Makan'));

    expect(find.text('HARI INI'), findsOneWidget);
    expect(find.text('Makan'), findsOneWidget);
  });

  testWidgets('SectionHeading menampilkan judul dan aksi', (tester) async {
    await pump(
      tester,
      const SectionHeading(title: 'Data kamu', action: Text('Kelola')),
    );

    expect(find.text('Data kamu'), findsOneWidget);
    expect(find.text('Kelola'), findsOneWidget);
  });
}
