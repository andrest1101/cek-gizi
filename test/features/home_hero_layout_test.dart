import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cekgizi/app.dart';
import 'package:cekgizi/core/storage/local_prefs.dart';
import 'package:cekgizi/features/chat/presentation/providers/chat_providers.dart';
import 'package:cekgizi/features/children/presentation/providers/children_providers.dart';
import 'package:cekgizi/features/growth/domain/entities/sex.dart';
import 'package:cekgizi/features/growth/presentation/providers/growth_providers.dart';
import 'package:cekgizi/features/meals/presentation/providers/meals_providers.dart';
import 'package:cekgizi/features/meals/presentation/widgets/piring_hero_card.dart';
import 'package:cekgizi/shared/widgets/hero_portrait.dart';

import '../fakes.dart';

/// Komposisi hero Beranda mengikuti referensi: kepala bayi sejajar bagian atas
/// pill, sisi kanan menempel ke tepi layar, dan kartu Piring berada di depan
/// tubuh bagian bawah. Tes ini menjaga angka komposisi agar tidak melenceng
/// lagi saat diubah.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const screenWidth = 360.0;

  Future<void> pumpHome(
    WidgetTester tester,
    Brightness brightness, {
    Sex sex = Sex.male,
  }) async {
    tester.view.physicalSize = const Size(screenWidth, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    SharedPreferences.setMockInitialValues({
      'onboarding_completed': true,
      'consent_version_accepted': '3',
      'auth_gate_dismissed': true,
    });
    final prefs = await LocalPrefs.load();
    final child = fakeChild(nickname: 'Veronika Al Fitri', sex: sex);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localPrefsProvider.overrideWithValue(prefs),
          childRepositoryProvider.overrideWithValue(
            FakeChildRepository([child]),
          ),
          growthRepositoryProvider.overrideWithValue(
            FakeGrowthRepository([
              fakeMeasurement(id: 'm1', childId: child.id),
            ]),
          ),
          permenkesTablesProvider.overrideWith(
            (ref) => Future.value(const FakeAnthropometryTables()),
          ),
          foodLogRepositoryProvider.overrideWithValue(FakeFoodLogRepository()),
          nutritionRulesProvider.overrideWith(
            (ref) => Future.value(fakeNutritionRules()),
          ),
          chatRepositoryProvider.overrideWithValue(FakeChatRepository()),
        ],
        child: const CekGiziApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final brightness in [Brightness.light, Brightness.dark]) {
    for (final sex in Sex.values) {
      testWidgets(
        'Hero Beranda: portrait naik, menempel tepi kanan, kartu di depan '
        '(${brightness.name}, ${sex.name})',
        (tester) async {
          await pumpHome(tester, brightness, sex: sex);
          expect(tester.takeException(), isNull);

        final portrait = tester.getRect(
          find.byKey(const Key('home-hero-portrait')),
        );

        // Hero memakai aset statis gender, bukan foto unggahan pengguna.
        final heroImage = tester.widget<Image>(
          find.descendant(
            of: find.byKey(const Key('home-hero-portrait')),
            matching: find.byType(Image),
          ),
        );
        expect(
          (heroImage.image as AssetImage).assetName,
          HeroPortrait.assetFor(sex),
        );
        final pill = tester.getRect(
          find.byKey(const Key('child-identity-pill')),
        );
        final card = tester.getRect(find.byType(PiringHeroCard));

        // Kepala sejajar bagian atas pill (toleransi 4dp untuk skala teks).
        expect(portrait.top, lessThanOrEqualTo(pill.top + 4));
        // Pill dibatasi 60% lebar layar (+padding halaman) agar tidak pernah
        // tertutup cutout anak di kanan.
        expect(pill.right, lessThanOrEqualTo(screenWidth * 0.6 + 24));
        // Tinggi anak yang terlihat di atas kartu ±188dp seperti referensi.
        expect(card.top - portrait.top, greaterThanOrEqualTo(180));
        // Sisi kanan cutout menempel ke tepi layar.
        expect(portrait.right, greaterThanOrEqualTo(screenWidth - 1));
        // Kartu menutup tubuh bagian bawah, bukan sebaliknya.
        expect(card.top, lessThan(portrait.bottom));
        // Jarak tepi kartu ke bawah pill ±124dp.
        expect(card.top - pill.bottom, closeTo(124, 6));

        // Urutan paint: dekorasi + portrait lebih dulu, kartu terakhir.
        final heroStack = tester
            .widgetList<Stack>(find.byType(Stack))
            .firstWhere(
              (stack) =>
                  stack.children.any((c) => c is Padding) &&
                  stack.children.any(
                    (c) => c is Positioned && c.child is IgnorePointer,
                  ),
            );
        final portraitIndex = heroStack.children.indexWhere(
          (c) => c is Positioned && c.child is IgnorePointer,
        );
        final cardIndex = heroStack.children.indexWhere((c) => c is Padding);
        expect(cardIndex, greaterThan(portraitIndex));

        // Dekorasi aksen tidak boleh naik melewati pill identitas: hero
        // dilukis setelah header, jadi ornamen yang naik akan menutupi nama.
        final accent = tester.getRect(find.byType(HomePortraitAccent));
        expect(accent.top, greaterThanOrEqualTo(pill.bottom));
        // Hanya blob + oval; tidak ada titik aksen kecil di area pill.
        expect(
          find.descendant(
            of: find.byType(HomePortraitAccent),
            matching: find.byType(DecoratedBox),
          ),
          findsNWidgets(2),
        );

        // Dekorasi tetap tidak menambah beban pembaca layar.
        expect(
          find.descendant(
            of: find.byType(HomePortraitAccent),
            matching: find.byType(Image),
          ),
          findsNothing,
        );
        },
      );
    }
  }
}
