import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_layout.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/children/domain/entities/child_profile.dart';
import 'package:cekgizi/features/children/presentation/providers/children_providers.dart';
import 'package:cekgizi/features/recipes/domain/entities/recipe.dart';
import 'package:cekgizi/features/recipes/presentation/providers/recipe_providers.dart';
import 'package:cekgizi/features/recipes/presentation/widgets/ingredient_checklist.dart';
import 'package:cekgizi/features/recipes/presentation/widgets/recipe_image.dart';
import 'package:cekgizi/features/recipes/presentation/widgets/recipe_log_sheet.dart';
import 'package:cekgizi/features/recipes/presentation/widgets/recipe_meta.dart';
import 'package:cekgizi/features/recipes/presentation/widgets/recipe_notices.dart';
import 'package:cekgizi/shared/widgets/content_frame.dart';
import 'package:cekgizi/shared/widgets/empty_state.dart';
import 'package:cekgizi/shared/widgets/error_card.dart';
import 'package:cekgizi/shared/widgets/skeleton.dart';

/// Detail resep (PRD §6.6): foto, identitas resep, bahan, langkah, catatan
/// keamanan, dan aksi "Catat sebagai makan". Seluruh teks berasal dari berkas
/// resep terkurasi.
///
/// Struktur v4.2: foto full-bleed dengan sudut bawah membulat + tombol kembali
/// mengambang, lalu judul editorial **di atas latar** (bukan kartu putih yang
/// menumpuk foto), strip fakta, bahan berbentuk checklist berprogres, langkah
/// sebagai timeline, dan catatan keamanan dalam satu kartu. Checklist bahan
/// hanya menyimpan status centang lokal di layar ini.
class RecipeDetailScreen extends ConsumerWidget {
  const RecipeDetailScreen({super.key, required this.recipeId});

  final String recipeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipeAsync = ref.watch(recipeByIdProvider(recipeId));
    final child = ref.watch(selectedChildProvider).value;
    final recipe = recipeAsync.value;

    return Scaffold(
      body: recipeAsync.when(
        loading: () => const _DetailSkeleton(),
        error: (error, stackTrace) => _DetailStatusShell(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: ErrorCard(
                message: AppStrings.recipesLoadError,
                onRetry: () => ref.invalidate(recipesProvider),
              ),
            ),
          ),
        ),
        data: (loaded) => loaded == null
            ? const _DetailStatusShell(child: _NotFound())
            : _DetailBody(recipe: loaded),
      ),
      bottomNavigationBar: recipe == null
          ? null
          : _LogBar(recipe: recipe, child: child),
    );
  }
}

/// Kembali ke katalog. `go` dipakai bila layar dibuka lewat tautan langsung
/// sehingga tidak ada halaman sebelumnya untuk di-pop.
void _goBack(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/recipes');
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return SafeArea(
      bottom: false,
      child: ContentFrame(
        child: CustomScrollView(
          key: const Key('recipe-detail-list'),
          slivers: [
            SliverToBoxAdapter(child: _PhotoHero(recipe: recipe)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.xl,
                AppSpacing.screenPadding,
                AppSpacing.xxxl,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate.fixed([
                  _TitleBlock(recipe: recipe),
                  const SizedBox(height: AppSpacing.sectionGap),
                  _SectionHeader(
                    icon: Icons.shopping_basket_outlined,
                    title: AppStrings.recipesIngredientsTitle,
                    trailing: AppStrings.recipesIngredientsCount(
                      recipe.ingredients.length,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  IngredientChecklist(ingredients: recipe.ingredients),
                  const SizedBox(height: AppSpacing.sectionGap),
                  _SectionHeader(
                    icon: Icons.format_list_numbered_rounded,
                    title: AppStrings.recipesStepsTitle,
                    trailing: AppStrings.recipesStepsCount(recipe.steps.length),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _StepTimeline(steps: recipe.steps),
                  const SizedBox(height: AppSpacing.sectionGap),
                  const _SectionHeader(
                    icon: Icons.health_and_safety_outlined,
                    title: AppStrings.recipesSafetyTitle,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SafetyCard(recipe: recipe),
                  const SizedBox(height: AppSpacing.lg),
                  _ReviewedNote(recipe: recipe),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    AppStrings.recipesDisclaimer,
                    style: AppTextStyles.label.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Foto resep full-bleed + tombol kembali mengambang.
class _PhotoHero extends StatelessWidget {
  const _PhotoHero({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Tinggi mengikuti lebar agar landscape/tablet tidak menampilkan foto
        // hampir satu layar penuh.
        final height = (constraints.maxWidth * 0.86)
            .clamp(220.0, 360.0)
            .toDouble();
        return Stack(
          children: [
            SizedBox(
              key: const Key('recipe-detail-hero'),
              height: height,
              width: double.infinity,
              child: RecipeImage(
                recipeId: recipe.id,
                groups: recipe.groups,
                heroTag: RecipeImage.heroTagFor(recipe.id),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(AppRadius.card),
                ),
              ),
            ),
            const Positioned(
              top: AppSpacing.md,
              left: AppSpacing.screenPadding,
              child: _BackButton(),
            ),
          ],
        );
      },
    );
  }
}

/// Tombol kembali bulat 48dp: tetap terbaca di atas foto maupun latar biasa.
class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Semantics(
      button: true,
      label: AppStrings.recipesBackTooltip,
      excludeSemantics: true,
      child: Tooltip(
        message: AppStrings.recipesBackTooltip,
        child: Material(
          color: AppSurfaces.cardColor(context),
          shape: CircleBorder(side: BorderSide(color: colors.outline)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const Key('recipe-detail-back'),
            customBorder: const CircleBorder(),
            onTap: () => _goBack(context),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(
                Icons.arrow_back_rounded,
                size: 22,
                color: colors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kerangka untuk keadaan memuat/galat/tidak ditemukan: header kembali
/// sederhana di atas konten, karena layar ini tidak memakai AppBar.
class _DetailStatusShell extends StatelessWidget {
  const _DetailStatusShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.sm,
              AppSpacing.screenPadding,
              0,
            ),
            child: const Align(
              alignment: Alignment.centerLeft,
              child: _BackButton(),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// Judul resep di atas latar: eyebrow, judul editorial, lalu strip fakta.
class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 14,
              decoration: BoxDecoration(
                color: colors.accent,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                AppStrings.recipesDetailTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.label.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          header: true,
          child: Text(
            recipe.title,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.screenTitle.copyWith(
              color: colors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: AppSurfaces.sunken(
            context,
            radius: AppRadius.control + 4,
          ),
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              RecipeMinutesMeta(minutes: recipe.minutes),
              RecipeBandPill(bandCode: recipe.ageBand.code),
              if (recipe.animalProtein) const RecipeProteinPill(),
            ],
          ),
        ),
      ],
    );
  }
}

/// Judul seksi dengan ikon tonal + jumlah item di kanan.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Semantics(
      header: true,
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 18, color: colors.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.titleMedium.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Text(
              trailing!,
              style: AppTextStyles.label.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Langkah memasak sebagai timeline bernomor (konektor hairline).
class _StepTimeline extends StatelessWidget {
  const _StepTimeline({required this.steps});

  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < steps.length; i++)
          _StepRow(
            number: i + 1,
            text: steps[i],
            isLast: i == steps.length - 1,
          ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.text,
    required this.isLast,
  });

  final int number;
  final String text;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Semantics(
      label: '${AppStrings.recipesStepSemantics(number)}. $text',
      excludeSemantics: true,
      child: Stack(
        children: [
          if (!isLast)
            Positioned(
              left: 13,
              top: 32,
              bottom: 0,
              child: Container(width: 2, color: colors.outline),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$number',
                  style: AppTextStyles.label.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: 2,
                    bottom: isLast ? 0 : AppSpacing.lg + AppSpacing.xs,
                  ),
                  child: Text(
                    text,
                    style: AppTextStyles.body.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Satu kartu berisi dua catatan keamanan (tekstur & alergen).
class _SafetyCard extends StatelessWidget {
  const _SafetyCard({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Container(
      key: const Key('recipe-safety-card'),
      clipBehavior: Clip.antiAlias,
      decoration: AppSurfaces.card(context),
      child: Column(
        children: [
          _SafetyRow(
            icon: Icons.soup_kitchen_rounded,
            background: colors.primaryContainer,
            foreground: colors.primary,
            label: AppStrings.recipesTextureLabel,
            note: recipe.textureNote,
          ),
          Divider(height: 1, indent: 68, color: colors.outline),
          _SafetyRow(
            icon: recipe.hasAllergenNote
                ? Icons.warning_amber_rounded
                : Icons.info_outline_rounded,
            background: recipe.hasAllergenNote
                ? colors.accentContainer
                : colors.surfaceVariant,
            foreground: recipe.hasAllergenNote
                ? colors.onAccentContainer
                : colors.textSecondary,
            label: AppStrings.recipesAllergenLabel,
            note: recipe.hasAllergenNote
                ? recipe.allergenNote
                : AppStrings.recipesNoAllergenNote,
          ),
        ],
      ),
    );
  }
}

class _SafetyRow extends StatelessWidget {
  const _SafetyRow({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.label,
    required this.note,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final String label;
  final String note;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: background,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 20, color: foreground),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.label.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  note,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Baris "ditinjau" (bila ada) atau penanda jujur belum ditinjau.
class _ReviewedNote extends StatelessWidget {
  const _ReviewedNote({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    if (!recipe.isReviewed) {
      return const RecipeReviewNotice(compact: true);
    }
    final text = recipe.reviewedOn != null
        ? AppStrings.recipesReviewedBy(recipe.reviewedBy!, recipe.reviewedOn!)
        : AppStrings.recipesReviewedByName(recipe.reviewedBy!);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppSurfaces.sunken(context, radius: AppRadius.control),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_outlined, size: 18, color: colors.statusGood),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.label.copyWith(color: colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogBar extends StatelessWidget {
  const _LogBar({required this.recipe, required this.child});

  final Recipe recipe;
  final ChildProfile? child;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final canLog = child != null;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outline, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.md,
            AppSpacing.screenPadding,
            AppSpacing.md,
          ),
          child: ContentFrame(
            maxWidth: AppLayout.formMaxWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!canLog) ...[
                  Text(
                    AppStrings.recipesLogNoChild,
                    style: AppTextStyles.label.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                FilledButton.icon(
                  key: const Key('recipe-detail-log'),
                  onPressed: canLog
                      ? () => showRecipeLogSheet(
                          context,
                          recipe: recipe,
                          childId: child!.id,
                        )
                      : null,
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
                  icon: const Icon(Icons.restaurant_rounded),
                  label: const Text(AppStrings.recipesLogCta),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: EmptyState(
          icon: Icons.menu_book_outlined,
          title: AppStrings.recipesNotFoundTitle,
          body: AppStrings.recipesNotFoundBody,
          action: FilledButton(
            onPressed: () => _goBack(context),
            child: const Text(AppStrings.recipesBackToCatalog),
          ),
        ),
      ),
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return _DetailStatusShell(
      child: ListView(
        padding: EdgeInsets.zero,
        children: const [
          Skeleton(height: 240, radius: 0),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.xl,
              AppSpacing.screenPadding,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Skeleton(width: 96, height: 12),
                SizedBox(height: AppSpacing.sm),
                Skeleton(height: 30),
                SizedBox(height: AppSpacing.sm),
                Skeleton(height: 30),
                SizedBox(height: AppSpacing.md),
                Skeleton(height: 48, radius: AppRadius.control + 4),
                SizedBox(height: AppSpacing.sectionGap),
                Skeleton(width: 140, height: 20),
                SizedBox(height: AppSpacing.md),
                Skeleton(height: 132, radius: AppRadius.card),
                SizedBox(height: AppSpacing.sectionGap),
                Skeleton(width: 180, height: 20),
                SizedBox(height: AppSpacing.md),
                Skeleton(height: 20),
                SizedBox(height: AppSpacing.sm),
                Skeleton(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
