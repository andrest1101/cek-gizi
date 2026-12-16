import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/shared/widgets/content_frame.dart';

void main() {
  Future<Size> pumpAndMeasure(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ContentFrame(
            child: Container(key: const Key('content'), color: Colors.red),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return tester.getSize(find.byKey(const Key('content')));
  }

  testWidgets('di ponsel konten memakai lebar penuh', (tester) async {
    expect(await pumpAndMeasure(tester, 360), const Size(360, 800));
  });

  testWidgets('di tablet konten dibatasi 720 dan dipusatkan', (tester) async {
    final size = await pumpAndMeasure(tester, 1024);
    expect(size.width, 720);
    // Padding 152 di kiri: titik tengah konten = tengah layar.
    final left = tester.getTopLeft(find.byKey(const Key('content'))).dx;
    expect(left, 152);
  });

  testWidgets('ContentFrame tidak memaksa tinggi setinggi layar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: ContentFrame(
            child: SizedBox(
              key: const Key('bar'),
              height: 64,
              child: const ColoredBox(color: Colors.green),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const Key('bar'))).height, 64);
  });
}
