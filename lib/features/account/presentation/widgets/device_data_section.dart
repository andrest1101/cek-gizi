import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/account/presentation/widgets/account_delete_dialog.dart';
import 'package:cekgizi/features/account/presentation/widgets/account_export_sheet.dart';
import 'package:cekgizi/shared/widgets/press_scale.dart';

/// Kartu data guest-only yang ringkas: aplikasi dipakai tanpa akun/email, dan
/// pengguna diberitahu secara jujur bahwa data ikut hilang bila aplikasi
/// dihapus. Ekspor data tetap aksi utama kartu; detail format ada di sheet
/// ekspor agar kartu tidak membengkak.
class DeviceDataSection extends ConsumerWidget {
  const DeviceDataSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppTheme.colorsOf(context);
    return Semantics(
      container: true,
      label: '${AppStrings.deviceDataTitle}. ${AppStrings.deviceDataWarning}',
      child: Container(
        key: const Key('device-data-section'),
        decoration: AppSurfaces.card(context),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xs,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(AppRadius.control),
                    ),
                    child: Icon(
                      Icons.phonelink_lock_rounded,
                      size: 20,
                      color: colors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.deviceDataTitle,
                        style: AppTextStyles.body.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppStrings.deviceDataWarning,
                        style: AppTextStyles.label.copyWith(
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w400,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            PressScale(
              child: FilledButton.tonalIcon(
                key: const Key('device-data-export'),
                onPressed: () => showExportSheet(context),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: const Icon(Icons.ios_share_rounded, size: 20),
                label: const Text(AppStrings.deviceDataExportAction),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('device-data-delete'),
                onPressed: () => confirmAccountDelete(context, ref),
                style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                icon: const Icon(Icons.delete_forever_outlined, size: 18),
                label: const Text(AppStrings.accountDeleteTitle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
