import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:cekgizi/core/navigation/app_page_transitions.dart';
import 'package:cekgizi/core/navigation/motion_branch_container.dart';
import 'package:cekgizi/core/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('MotionBranchContainer menganimasikan tab dan menjaga state', (
    tester,
  ) async {
    final current = ValueNotifier<int>(0);
    addTearDown(current.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: ValueListenableBuilder<int>(
            valueListenable: current,
            builder: (context, index, _) => MotionBranchContainer(
              currentIndex: index,
              children: const [
                _CounterBranch(label: 'A'),
                _CounterBranch(label: 'B'),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('A:0'), findsOneWidget);
    expect(find.text('B:0'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('counter-A')));
    await tester.pump();
    expect(find.text('A:1'), findsOneWidget);

    current.value = 1;
    await tester.pump();
    expect(find.text('A:1'), findsNothing);
    expect(find.text('B:0'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 125));
    final mid = tester
        .widget<Opacity>(
          find
              .ancestor(of: find.text('B:0'), matching: find.byType(Opacity))
              .first,
        )
        .opacity;
    expect(mid, greaterThan(0));
    expect(mid, lessThan(1));

    await tester.pumpAndSettle();
    final end = tester
        .widget<Opacity>(
          find
              .ancestor(of: find.text('B:0'), matching: find.byType(Opacity))
              .first,
        )
        .opacity;
    expect(end, 1);

    current.value = 0;
    await tester.pumpAndSettle();
    expect(find.text('A:1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('MotionBranchContainer langsung final saat kurangi animasi', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final current = ValueNotifier<int>(0);
    addTearDown(current.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: ValueListenableBuilder<int>(
            valueListenable: current,
            builder: (context, index, _) => MotionBranchContainer(
              currentIndex: index,
              children: const [
                _CounterBranch(label: 'A'),
                _CounterBranch(label: 'B'),
              ],
            ),
          ),
        ),
      ),
    );

    final start = tester
        .widget<Opacity>(
          find
              .ancestor(of: find.text('A:0'), matching: find.byType(Opacity))
              .first,
        )
        .opacity;
    expect(start, 1);

    current.value = 1;
    await tester.pump();
    final end = tester
        .widget<Opacity>(
          find
              .ancestor(of: find.text('B:0'), matching: find.byType(Opacity))
              .first,
        )
        .opacity;
    expect(end, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('appMotionPage: push bergeser halus lalu kembali', (
    tester,
  ) async {
    final router = _buildRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
    );
    await tester.pumpAndSettle();
    expect(find.text('Root'), findsOneWidget);

    router.push('/detail');
    await tester.pump();
    await tester.pump();
    expect(find.text('Detail'), findsOneWidget);
    final slide = tester.widget<SlideTransition>(
      find
          .ancestor(
            of: find.text('Detail'),
            matching: find.byType(SlideTransition),
          )
          .first,
    );
    expect(slide.position.value.dy, greaterThan(0));

    await tester.pump(const Duration(milliseconds: 125));
    await tester.pumpAndSettle();
    final settled = tester.widget<SlideTransition>(
      find
          .ancestor(
            of: find.text('Detail'),
            matching: find.byType(SlideTransition),
          )
          .first,
    );
    expect(settled.position.value, Offset.zero);

    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('Detail'), findsNothing);
    expect(find.text('Root'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('appMotionPage: scan memakai fade + scale, reduce motion final', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final router = _buildRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
    );
    await tester.pumpAndSettle();

    router.push('/scan');
    await tester.pump();
    await tester.pump();
    expect(find.text('Scan'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('Scan'),
        matching: find.byType(SlideTransition),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}

class _CounterBranch extends StatefulWidget {
  const _CounterBranch({required this.label});

  final String label;

  @override
  State<_CounterBranch> createState() => _CounterBranchState();
}

class _CounterBranchState extends State<_CounterBranch> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${widget.label}:$_count'),
          TextButton(
            key: ValueKey('counter-${widget.label}'),
            onPressed: () => setState(() => _count++),
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }
}

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => appMotionPage(
          context: context,
          state: state,
          child: const _PageScaffold(label: 'Root'),
        ),
      ),
      GoRoute(
        path: '/detail',
        pageBuilder: (context, state) => appMotionPage(
          context: context,
          state: state,
          style: AppPageTransitionStyle.push,
          child: const _PageScaffold(label: 'Detail'),
        ),
      ),
      GoRoute(
        path: '/scan',
        pageBuilder: (context, state) => appMotionPage(
          context: context,
          state: state,
          style: AppPageTransitionStyle.scan,
          child: const _PageScaffold(label: 'Scan'),
        ),
      ),
    ],
  );
}

class _PageScaffold extends StatelessWidget {
  const _PageScaffold({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text(label)));
  }
}
