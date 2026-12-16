import 'package:flutter/material.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/recipes/domain/entities/recipe.dart';

/// Checklist bahan saat memasak - status murni lokal di layar ini, tidak
/// disimpan dan tidak dikirim ke mana pun. Centang memakai ikon + teks, bukan
/// warna saja (PRD §7.7).
///
/// v4.2: progres tampil sebagai bar tipis + teks, jumlah bahan ada di takaran
/// tonal supaya kolom nama tetap lapang di 360dp @1,3.
class IngredientChecklist extends StatefulWidget {
  const IngredientChecklist({super.key, required this.ingredients});

  final List<RecipeIngredient> ingredients;

  @override
  State<IngredientChecklist> createState() => _IngredientChecklistState();
}

class _IngredientChecklistState extends State<IngredientChecklist> {
  final Set<int> _checked = <int>{};

  void _toggle(int index) {
    setState(() {
      if (!_checked.remove(index)) _checked.add(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final total = widget.ingredients.length;
    final done = _checked.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.recipesIngredientsHint,
          style: AppTextStyles.bodySmall.copyWith(color: colors.textSecondary),
        ),
        if (done > 0) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(Icons.check_circle_rounded, size: 16, color: colors.primary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  AppStrings.recipesChecklistProgress(done, total),
                  style: AppTextStyles.label.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => setState(_checked.clear),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                ),
                child: const Text(AppStrings.recipesChecklistReset),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                value: done / total,
                minHeight: 4,
                backgroundColor: colors.surfaceVariant,
                color: colors.primary,
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: AppSurfaces.card(context),
          child: Column(
            children: [
              for (var i = 0; i < total; i++) ...[
                if (i > 0) Divider(height: 1, color: colors.outline),
                _IngredientRow(
                  ingredient: widget.ingredients[i],
                  checked: _checked.contains(i),
                  onTap: () => _toggle(i),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({
    required this.ingredient,
    required this.checked,
    required this.onTap,
  });

  final RecipeIngredient ingredient;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Semantics(
      checked: checked,
      label: AppStrings.recipesIngredientSemantics(
        ingredient.name,
        ingredient.amount,
      ),
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: AppSurfaces.cardColor(context),
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 60),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: checked ? colors.primary : colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppRadius.control / 2),
                    border: checked
                        ? null
                        : Border.all(color: colors.outline, width: 1),
                  ),
                  alignment: Alignment.center,
                  child: checked
                      ? Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: colors.onPrimary,
                        )
                      : null,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    ingredient.name,
                    style: AppTextStyles.body.copyWith(
                      color: checked
                          ? colors.textSecondary
                          : colors.textPrimary,
                      decoration: checked ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: AppSurfaces.sunken(
                      context,
                      radius: AppRadius.pill,
                    ),
                    child: Text(
                      ingredient.amount,
                      textAlign: TextAlign.end,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.label.copyWith(
                        color: checked
                            ? colors.textSecondary
                            : colors.textPrimary,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
