import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/core/theme/app_motion.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/shared/widgets/motion/animated_count.dart';
import 'package:cekgizi/shared/widgets/motion/fade_slide_in.dart';
import 'package:cekgizi/shared/widgets/motion/pulse_once.dart';
import 'package:cekgizi/shared/widgets/motion/staggered_reveal.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    bool reduceMotion = false,
  }) async {
    if (reduceMotion) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: child),
      ),
    );
  }

  double opacityOf(WidgetTester tester, String text) {
    return tester
        .widget<Opacity>(
          find
              .ancestor(of: find.text(text), matching: find.byType(Opacity))
              .first,
        )
        .opacity;
  }

  testWidgets('FadeSlideIn muncul bertahap lalu selesai di keadaan akhir', (
    tester,
  ) async {
    await pump(tester, const Center(child: FadeSlideIn(child: Text('Isi'))));

    expect(find.text('Isi'), findsOneWidget);
    expect(opacityOf(tester, 'Isi'), 0);

    await tester.pump(const Duration(milliseconds: 125));
    expect(opacityOf(tester, 'Isi'), greaterThan(0));
    expect(opacityOf(tester, 'Isi'), lessThan(1));

    await tester.pumpAndSettle();
    expect(opacityOf(tester, 'Isi'), 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FadeSlideIn menghormati kurangi animasi', (tester) async {
    await pump(
      tester,
      const Center(child: FadeSlideIn(child: Text('Isi'))),
      reduceMotion: true,
    );

    expect(find.text('Isi'), findsOneWidget);
    expect(
      find.ancestor(of: find.text('Isi'), matching: find.byType(Opacity)),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('StaggeredReveal memberi jeda bertingkat dan tidak mengulang', (
    tester,
  ) async {
    final rebuild = ValueNotifier<int>(0);
    addTearDown(rebuild.dispose);

    await pump(
      tester,
      Column(
        children: [
          for (var index = 0; index < 3; index++)
            ValueListenableBuilder<int>(
              valueListenable: rebuild,
              builder: (context, _, _) =>
                  StaggeredReveal(index: index, child: Text('Item $index')),
            ),
        ],
      ),
    );

    expect(opacityOf(tester, 'Item 0'), 0);
    expect(opacityOf(tester, 'Item 2'), 0);

    await tester.pump(const Duration(milliseconds: 60));
    expect(opacityOf(tester, 'Item 0'), greaterThan(0));
    expect(opacityOf(tester, 'Item 2'), 0);

    await tester.pumpAndSettle();
    expect(opacityOf(tester, 'Item 0'), 1);
    expect(opacityOf(tester, 'Item 2'), 1);

    // Rebuild biasa tidak memutar ulang animasi yang sudah selesai.
    rebuild.value++;
    await tester.pump();
    expect(opacityOf(tester, 'Item 0'), 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('staggerDelay dibatasi dan nol saat kurangi animasi', (
    tester,
  ) async {
    final delays = <int, Duration>{};
    late BuildContext captured;
    await pump(
      tester,
      Builder(
        builder: (context) {
          captured = context;
          return const SizedBox.shrink();
        },
      ),
    );
    for (final index in const [-1, 0, 5, 6, 100]) {
      delays[index] = AppMotion.staggerDelay(captured, index);
    }
    expect(delays[-1], Duration.zero);
    expect(delays[0], Duration.zero);
    expect(delays[5], const Duration(milliseconds: 200));
    expect(delays[6], const Duration(milliseconds: 200));
    expect(delays[100], const Duration(milliseconds: 200));

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            expect(AppMotion.staggerDelay(context, 4), Duration.zero);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });

  testWidgets('AnimatedCount menghitung naik dengan semantics nilai akhir', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await pump(
      tester,
      const Center(child: AnimatedCount(value: 10, format: _formatRounded)),
    );

    expect(find.text('0'), findsOneWidget);
    expect(tester.getSemantics(find.byType(AnimatedCount)).label, '10');

    await tester.pump(const Duration(milliseconds: 125));
    final mid = tester
        .widget<Text>(
          find.descendant(
            of: find.byType(AnimatedCount),
            matching: find.byType(Text),
          ),
        )
        .data;
    expect(mid, isNot('0'));
    expect(mid, isNot('10'));
    expect(tester.getSemantics(find.byType(AnimatedCount)).label, '10');

    await tester.pumpAndSettle();
    expect(find.text('10'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('AnimatedCount memperbarui nilai dan reduce motion langsung', (
    tester,
  ) async {
    final value = ValueNotifier<int>(10);
    addTearDown(value.dispose);

    await pump(
      tester,
      Center(
        child: ValueListenableBuilder<int>(
          valueListenable: value,
          builder: (context, current, _) =>
              AnimatedCount(value: current, format: _formatRounded),
        ),
      ),
    );
    await tester.pumpAndSettle();

    value.value = 20;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 125));
    final mid = tester
        .widget<Text>(
          find.descendant(
            of: find.byType(AnimatedCount),
            matching: find.byType(Text),
          ),
        )
        .data;
    expect(mid, isNot('10'));
    expect(mid, isNot('20'));
    await tester.pumpAndSettle();
    expect(find.text('20'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Pump ulang dengan reduce motion: nilai akhir langsung tampil.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(
          body: Center(child: AnimatedCount(value: 35, format: _formatRounded)),
        ),
      ),
    );
    expect(find.text('35'), findsOneWidget);
  });

  testWidgets('PulseOnce berdenyut satu kali saat trigger berubah', (
    tester,
  ) async {
    final trigger = ValueNotifier<int>(0);
    addTearDown(trigger.dispose);

    await pump(
      tester,
      Center(
        child: ValueListenableBuilder<int>(
          valueListenable: trigger,
          builder: (context, current, _) => PulseOnce(
            trigger: current,
            scale: 1.05,
            child: const Text('Pulsa'),
          ),
        ),
      ),
    );

    double scale() {
      final transform = tester.widget<Transform>(
        find
            .ancestor(of: find.text('Pulsa'), matching: find.byType(Transform))
            .first,
      );
      return transform.transform.getMaxScaleOnAxis();
    }

    expect(scale(), closeTo(1, 0.0001));

    trigger.value = 1;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(scale(), greaterThan(1.01));

    await tester.pumpAndSettle();
    expect(scale(), closeTo(1, 0.0001));
    expect(tester.takeException(), isNull);
  });

  testWidgets('PulseOnce tidak berdenyut saat kurangi animasi', (tester) async {
    final trigger = ValueNotifier<int>(0);
    addTearDown(trigger.dispose);

    await pump(
      tester,
      Center(
        child: ValueListenableBuilder<int>(
          valueListenable: trigger,
          builder: (context, current, _) =>
              PulseOnce(trigger: current, child: const Text('Pulsa')),
        ),
      ),
      reduceMotion: true,
    );

    expect(
      find.descendant(
        of: find.byType(PulseOnce),
        matching: find.byType(Transform),
      ),
      findsNothing,
    );
    trigger.value = 1;
    await tester.pumpAndSettle();
    expect(find.text('Pulsa'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

String _formatRounded(num value) => value.round().toString();
