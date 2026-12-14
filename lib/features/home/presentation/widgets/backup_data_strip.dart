import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/storage/local_prefs.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/account/presentation/widgets/account_export_sheet.dart';
import 'package:cekgizi/shared/widgets/press_scale.dart';

/// Pengingat ringan di Beranda bahwa data hidup di perangkat, dengan aksi
/// cadangan yang bisa dipakai kapan saja tanpa membuka Pengaturan.
class BackupDataStrip extends StatelessWidget {
  const BackupDataStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Semantics(
      container: true,
      label:
          '${AppStrings.homeBackupStrip}. ${AppStrings.deviceDataExportAction}',
      child: Container(
        key: const Key('home-backup-strip'),
        decoration: AppSurfaces.sunken(context),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Icon(Icons.phonelink_lock_rounded, size: 18, color: colors.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                AppStrings.homeBackupStrip,
                style: AppTextStyles.label.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            PressScale(
              child: TextButton(
                onPressed: () => showExportSheet(context),
                style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                child: const Text(AppStrings.homeBackupStripAction),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tips sekali jalan setelah anak pertama tersimpan. Bisa ditutup dan tidak
/// pernah menghalangi aksi utama di Beranda.
class BackupTipCard extends ConsumerStatefulWidget {
  const BackupTipCard({super.key});

  @override
  ConsumerState<BackupTipCard> createState() => _BackupTipCardState();
}

class _BackupTipCardState extends ConsumerState<BackupTipCard> {
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final prefs = ref.watch(localPrefsProvider);
    if (_dismissed || prefs.isBackupTipSeen) return const SizedBox.shrink();

    Future<void> dismiss() async {
      await prefs.setBackupTipSeen();
      if (mounted) setState(() => _dismissed = true);
    }

    return Semantics(
      container: true,
      label: '${AppStrings.backupTipTitle}. ${AppStrings.backupTipBody}',
      child: Container(
        key: const Key('home-backup-tip'),
        decoration: AppSurfaces.card(context),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                  ),
                  child: Icon(
                    Icons.backup_rounded,
                    size: 20,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.backupTipTitle,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppStrings.backupTipBody,
                        style: AppTextStyles.label.copyWith(
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w400,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.tonal(
                  onPressed: () async {
                    await dismiss();
                    if (context.mounted) showExportSheet(context);
                  },
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                  child: const Text(AppStrings.backupTipAction),
                ),
                TextButton(
                  onPressed: dismiss,
                  style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                  child: const Text(AppStrings.backupTipDismiss),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
