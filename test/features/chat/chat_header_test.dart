import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/chat/presentation/widgets/chat_header.dart';
import 'package:cekgizi/features/chat/presentation/widgets/tanya_ai_mark.dart';
import 'package:cekgizi/features/chat/presentation/widgets/tanya_bubble.dart';

/// Header Tanya Gizi (v4.5): identitas cukup teks "Asisten edukasi gizi" -
/// tanpa judul "Tanya Gizi" dan tanpa logo di sampingnya.
void main() {
  for (final brightness in [Brightness.light, Brightness.dark]) {
    testWidgets('header hanya berisi teks identitas (${brightness.name})', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: brightness == Brightness.light
              ? AppTheme.light()
              : AppTheme.dark(),
          home: Scaffold(
            body: ChatHeader(
              onClose: () {},
              onClearHistory: () {},
              canClear: true,
              onAbout: () {},
            ),
          ),
        ),
      );

      expect(find.text(AppStrings.tanyaHeaderSubtitle), findsOneWidget);
      expect(find.text(AppStrings.tanyaTitle), findsNothing);
      expect(find.byType(TanyaAiMark), findsNothing);

      // Menu tetap menyediakan Tentang dan hapus riwayat.
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.tanyaAboutTitle), findsOneWidget);
      expect(find.text(AppStrings.tanyaDeleteHistory), findsOneWidget);
    });
  }

  testWidgets('FAB Tanya menampilkan maskot berwarna asli tanpa tint', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(floatingActionButton: TanyaBubble()),
      ),
    );

    final mark = tester.widget<TanyaAiMark>(find.byType(TanyaAiMark));
    expect(mark.size, 56);
    expect(mark.preserveColors, isTrue);
    expect(mark.color, isNull);

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isA<AssetImage>());
    expect((image.image as AssetImage).assetName, TanyaAiMark.assetPath);
    expect(image.color, isNull);
    expect(image.colorBlendMode, isNull);
  });
}
