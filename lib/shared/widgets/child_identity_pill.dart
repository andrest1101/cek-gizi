import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/children/domain/entities/child_profile.dart';
import 'package:cekgizi/features/children/presentation/providers/children_providers.dart';
import 'package:cekgizi/features/children/presentation/widgets/child_photo_avatar.dart';
import 'package:cekgizi/shared/widgets/child_switcher.dart';

/// Identitas anak yang bisa diketuk untuk berpindah profil.
class ChildIdentityPill extends ConsumerWidget {
  const ChildIdentityPill({super.key, this.child});

  final ChildProfile? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = child ?? ref.watch(selectedChildProvider).value;
    if (selected == null) return const SizedBox.shrink();
    final colors = AppTheme.colorsOf(context);
    final age = selected.ageLabel(DateTime.now());

    return Semantics(
      button: true,
      label: '${selected.nickname}, $age. Ganti anak',
      onTap: () => showChildSwitcherSheet(context),
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: InkWell(
          key: const Key('child-identity-pill'),
          onTap: () => showChildSwitcherSheet(context),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppSurfaces.cardColor(context),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: colors.outline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ChildPhotoAvatar(child: selected, size: 36),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selected.nickname,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        age,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(Icons.expand_more_rounded, color: colors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
