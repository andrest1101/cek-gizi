import 'package:flutter/material.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/shared/widgets/settings_tile.dart';

/// Ringkasan privasi yang jujur: apa yang tersimpan di server, apa yang
/// hanya ada di perangkat, dan apa yang dibuang setelah dipakai.
class AccountPrivacyCard extends StatelessWidget {
  const AccountPrivacyCard({super.key, this.onDelete, this.onExport, this.embedded = false});

  /// `true` bila di dalam kartu grup Pengaturan: tanpa dekorasi kartu
  /// sendiri; label subseksi "Privasi & data" ditampilkan di atasnya.
  final bool embedded;

  /// Callback keterbukaan dialog hapus akun.
  final VoidCallback? onDelete;

  /// Callback membuka alur ekspor data.
  final VoidCallback? onExport;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Container(
      decoration: embedded ? null : AppSurfaces.card(context),
      clipBehavior: embedded ? Clip.none : Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (embedded)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                0,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  AppStrings.accountPrivacyTitle,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ),
          const SettingsTile(
            icon: Icons.child_care_rounded,
            title: AppStrings.accountPrivacyChildTitle,
            subtitle: AppStrings.accountPrivacyChildBody,
          ),
          Divider(height: 1, indent: 68, color: colors.outline),
          const SettingsTile(
            icon: Icons.face_retouching_natural_rounded,
            title: AppStrings.accountPrivacyPhotoTitle,
            subtitle: AppStrings.accountPrivacyPhotoBody,
          ),
          Divider(height: 1, indent: 68, color: colors.outline),
          const SettingsTile(
            icon: Icons.photo_camera_rounded,
            title: AppStrings.accountPrivacyFoodTitle,
            subtitle: AppStrings.accountPrivacyFoodBody,
          ),
          Divider(height: 1, indent: 68, color: colors.outline),
          const SettingsTile(
            icon: Icons.notifications_active_outlined,
            title: AppStrings.accountPrivacyReminderTitle,
            subtitle: AppStrings.accountPrivacyReminderBody,
          ),
          Divider(height: 1, indent: 68, color: colors.outline),
          SettingsTile(
            icon: Icons.ios_share_rounded,
            title: AppStrings.accountExportTitle,
            subtitle: AppStrings.accountExportTileSubtitle,
            onTap: onExport,
          ),
          Divider(height: 1, indent: 68, color: colors.outline),
          SettingsTile(
            icon: Icons.delete_forever_outlined,
            iconColor: colors.statusAlert,
            title: AppStrings.accountDeleteTitle,
            subtitle: AppStrings.accountDeleteTileSubtitle,
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}
