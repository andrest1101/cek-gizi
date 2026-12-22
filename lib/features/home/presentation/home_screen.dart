import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:cekgizi/core/config/app_config.dart';
import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/utils/greeting.dart';
import 'package:cekgizi/core/utils/date_format.dart';
import 'package:cekgizi/features/children/domain/entities/child_profile.dart';
import 'package:cekgizi/features/children/presentation/providers/children_providers.dart';
import 'package:cekgizi/features/meals/presentation/providers/meals_providers.dart';
import 'package:cekgizi/features/growth/presentation/widgets/growth_status_card.dart';
import 'package:cekgizi/features/meals/presentation/widgets/piring_hero_card.dart';
import 'package:cekgizi/features/meals/presentation/widgets/piring_tips_card.dart';
import 'package:cekgizi/features/meals/presentation/widgets/week_strip.dart';
import 'package:cekgizi/features/chat/presentation/widgets/tanya_bubble.dart';
import 'package:cekgizi/shared/illustrations/seedling_illustration.dart';
import 'package:cekgizi/shared/widgets/botanical_backdrop.dart';
import 'package:cekgizi/shared/widgets/child_identity_pill.dart';
import 'package:cekgizi/shared/widgets/content_frame.dart';
import 'package:cekgizi/shared/widgets/editorial_header.dart';
import 'package:cekgizi/shared/widgets/empty_state.dart';
import 'package:cekgizi/shared/widgets/error_card.dart';
import 'package:cekgizi/shared/widgets/hero_portrait.dart';
import 'package:cekgizi/shared/widgets/motion/staggered_reveal.dart';
import 'package:cekgizi/shared/widgets/skeleton.dart';

/// Beranda (PRD §6.3, v2.1): sapaan + anak aktif + ringkasan hari ini.
///
/// Header sengaja hanya berisi sapaan: aksi "Kelola anak" pindah ke sheet
/// ganti anak & tab Akun, "Pengaturan" pindah ke tab Akun, dan kamera pindah
/// ke tab Makan. Satu layar = satu aksi utama (di sini: ringkasan).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenAsync = ref.watch(childrenListProvider);

    return Scaffold(
      floatingActionButton: const TanyaBubble(),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: ContentFrame(
            child: ListView(
              key: const Key('home-list'),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.md,
                AppSpacing.screenPadding,
                AppSpacing.xxxl + AppSpacing.lg,
              ),
              children: [
                BotanicalBackdrop(
                  child: _HomeHeader(
                    child: childrenAsync.value?.isNotEmpty == true
                        ? ref.watch(selectedChildProvider).value
                        : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                childrenAsync.when(
                  loading: () => const _HomeSkeleton(),
                  error: (error, stackTrace) => ErrorCard(
                    message: AppStrings.homeLoadError,
                    onRetry: () => ref.invalidate(childrenListProvider),
                  ),
                  data: (children) {
                    if (children.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.lg),
                        child: EmptyState(
                          icon: Icons.child_care_rounded,
                          illustration: const SeedlingIllustration(),
                          title: AppStrings.childEmptyTitle,
                          body: AppStrings.childEmptyBody,
                          action: FilledButton(
                            onPressed: () => context.push('/children/add'),
                            child: const Text(AppStrings.childEmptyCta),
                          ),
                        ),
                      );
                    }
                    final selectedChild = ref
                        .watch(selectedChildProvider)
                        .value;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 3 blok berhierarki: fokus hari ini → minggu ini →
                        // tumbuh ringkas (tips jadi baris di dalamnya).
                        if (selectedChild != null) ...[
                          StaggeredReveal(
                            key: ValueKey(
                              'home-hero-reveal-${selectedChild.id}',
                            ),
                            index: 0,
                            child: _HomeHero(
                              key: ValueKey('home-hero-${selectedChild.id}'),
                              child: selectedChild,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sectionGap),
                          StaggeredReveal(
                            index: 1,
                            child: HomeWeekChips(childId: selectedChild.id),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.sectionGap),
                        StaggeredReveal(
                          index: selectedChild == null ? 0 : 2,
                          child: GrowthStatusCard(
                            footer: const Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                PiringTipsCard(),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: _GrowthLink(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(childrenListProvider);
    await ref
        .read(childrenListProvider.future)
        .catchError((Object _) => <ChildProfile>[]);
  }
}

class _HomeHeader extends ConsumerWidget {
  const _HomeHeader({this.child});

  final ChildProfile? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final selectedChild = child;
    final childName = selectedChild?.nickname;
    // Berlangganan data catatan hari ini: saat resume/tengah malam
    // (lihat `TodayWatcher`), header ini ikut dibangun ulang dengan tanggal
    // yang benar. Tidak memicu jaringan tambahan - provider yang sama.
    if (selectedChild != null) {
      ref.watch(foodLogsProvider(selectedChild.id));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EditorialHeader(
          eyebrow: IdDateFormat.eyebrow(now),
          title: childName == null
              ? AppConfig.appName
              : AppStrings.homeGreeting(Greeting.of(now), childName),
          subtitle: AppStrings.homeSubtitle,
        ),
        if (selectedChild != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              // Sisakan ruang untuk cutout anak di kanan; nama panjang
              // dipendekkan dengan elipsis, bukan menabrak foto.
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.6,
              ),
              child: ChildIdentityPill(child: selectedChild),
            ),
          ),
        ],
      ],
    );
  }
}

class _HomeHero extends StatelessWidget {
  const _HomeHero({super.key, required this.child});

  final ChildProfile child;

  /// Komposisi mengikuti referensi Beranda: kepala bayi sejajar bagian atas
  /// pill identitas, sisi kanan menempel ke tepi layar, dan tubuh bagian bawah
  /// masuk ke belakang kartu. Angka ini dihitung dari tinggi pill 52–66dp
  /// (skala teks 1,0–1,3) agar teks header tidak pernah tertutup.
  ///
  /// Dekorasi digambar setelah header (urutan anak di dalam daftar), jadi
  /// aksen tidak boleh naik melewati tepi atas hero: kalau naik, warnanya
  /// menimpa pill identitas dan nama anak terlihat pudar/tertutup.
  static const double _cardTop = 112;
  static const double _portraitTop = -76;
  static const double _portraitBleed = 22;
  static const double _accentTop = 0;
  static const double _accentBleed = 28;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned(
          top: _accentTop,
          right: -_accentBleed,
          child: IgnorePointer(child: HomePortraitAccent()),
        ),
        Positioned(
          top: _portraitTop,
          right: -_portraitBleed,
          child: IgnorePointer(
            child: HeroPortrait(
              key: const Key('home-hero-portrait'),
              child: child,
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: _cardTop),
          child: PiringHeroCard(),
        ),
      ],
    );
  }
}

class _GrowthLink extends StatelessWidget {
  const _GrowthLink();

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => context.go('/growth'),
      style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
      icon: const Icon(Icons.trending_up_rounded, size: 18),
      label: const Text(AppStrings.homeGrowthAction),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Skeleton(height: 56),
        SizedBox(height: AppSpacing.lg),
        Skeleton(height: 72),
        SizedBox(height: AppSpacing.lg),
        Skeleton(height: 320, radius: AppRadius.card + AppSpacing.xs),
        SizedBox(height: AppSpacing.lg),
        Skeleton(height: 236),
      ],
    );
  }
}
