import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/meals/presentation/widgets/food_group_logo.dart';
import 'package:cekgizi/features/children/domain/entities/child_profile.dart';
import 'package:cekgizi/features/growth/domain/entities/sex.dart';
import 'package:cekgizi/shared/widgets/botanical_backdrop.dart';
import 'package:cekgizi/shared/widgets/editorial_header.dart';
import 'package:cekgizi/shared/widgets/hero_portrait.dart';
import 'package:cekgizi/shared/widgets/group_legend.dart';
import 'package:cekgizi/shared/widgets/status_strip.dart';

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

  testWidgets('EditorialHeader displays its hierarchy', (tester) async {
    await pump(
      tester,
      const EditorialHeader(
        eyebrow: 'hari ini',
        title: 'Selamat pagi, Nara',
        subtitle: 'Catatan kecil untuk hari ini.',
      ),
    );
    expect(find.text('HARI INI'), findsOneWidget);
    expect(find.text('Selamat pagi, Nara'), findsOneWidget);
    expect(find.text('Catatan kecil untuk hari ini.'), findsOneWidget);
  });

  testWidgets('BotanicalBackdrop excludes decorative painter semantics', (
    tester,
  ) async {
    await pump(tester, const BotanicalBackdrop(child: Text('Isi')));
    expect(find.text('Isi'), findsOneWidget);
    expect(find.byType(BotanicalBackdrop), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('GroupLegend renders all groups and explicit states', (
    tester,
  ) async {
    await pump(
      tester,
      const GroupLegend(
        codes: [
          'breast_milk',
          'grains_tubers',
          'legumes_nuts',
          'dairy',
          'flesh',
          'eggs',
          'vit_a_fruit_veg',
          'other_fruit_veg',
        ],
        met: {'breast_milk', 'eggs'},
        columns: 2,
      ),
    );
    expect(find.text('ASI'), findsOneWidget);
    expect(find.text('Makanan pokok'), findsOneWidget);
    // Teks status hanya muncul sekali di kunci legenda, bukan di tiap ubin.
    expect(find.text('Belum tercatat'), findsOneWidget);
    expect(find.text('Tercatat'), findsOneWidget);
    // 2 ubin tercatat + 1 ikon kunci; 6 ubin belum + 1 ikon kunci.
    expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(3));
    expect(find.byIcon(Icons.circle_outlined), findsNWidgets(7));
    expect(find.byType(FoodGroupLogo), findsNWidgets(8));
    expect(tester.takeException(), isNull);
  });

  testWidgets('GroupLegend tetap ringkas di 360dp @1,3', (tester) async {
    // Muat font aplikasi agar pengukuran tinggi memakai metrik nyata,
    // bukan font uji Ahem yang lebih lebar.
    final loader = FontLoader('PlusJakartaSans')
      ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-SemiBold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-Bold.ttf'));
    await loader.load();

    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    const codes = [
      'breast_milk',
      'grains_tubers',
      'legumes_nuts',
      'dairy',
      'flesh',
      'eggs',
      'vit_a_fruit_veg',
      'other_fruit_veg',
    ];
    await pump(
      tester,
      const Padding(
        padding: EdgeInsets.all(40),
        child: GroupLegend(
          codes: codes,
          met: {'breast_milk', 'eggs'},
          columns: 2,
        ),
      ),
    );

    final size = tester.getSize(find.byType(GroupLegend));
    // Sebelumnya (status teks di tiap ubin) legenda memakan ±440dp.
    expect(size.height, lessThan(300));
    // Semua ubin wajib sama tinggi, termasuk ASI yang namanya satu baris.
    final heights = [
      for (final code in codes)
        tester.getRect(find.byKey(ValueKey('group-legend-item-$code'))).height,
    ];
    for (final height in heights) {
      expect(height, closeTo(heights.first, 0.01));
      expect(height, greaterThanOrEqualTo(52));
    }
    expect(find.text(AppStrings.groupVitAFruitVegShort), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('StatusStrip always pairs icon and text', (tester) async {
    await pump(
      tester,
      const StatusStrip(
        icon: Icons.info_outline_rounded,
        label: 'Belum ada protein hewani hari ini.',
        tone: StatusStripTone.attention,
      ),
    );
    expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
    expect(find.text('Belum ada protein hewani hari ini.'), findsOneWidget);
  });

  testWidgets('HeroPortrait memilih aset statis sesuai jenis kelamin', (
    tester,
  ) async {
    Future<String?> assetOf(Sex sex) async {
      final child = ChildProfile(
        id: 'child-1',
        nickname: 'Nara',
        birthDate: DateTime(2025, 1, 1),
        sex: sex,
        avatarKey: 'sprout',
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(body: HeroPortrait(child: child)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(HeroPortrait), findsOneWidget);
      final image = tester.widget<Image>(find.byType(Image));
      return (image.image as AssetImage).assetName;
    }

    expect(await assetOf(Sex.female), HeroPortrait.girlAsset);
    expect(await assetOf(Sex.male), HeroPortrait.boyAsset);
    expect(tester.takeException(), isNull);
  });
}
