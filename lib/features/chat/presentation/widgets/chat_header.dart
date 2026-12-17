import 'package:flutter/material.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';

/// Header Tanya Gizi: konteks layanan dan aksi menu.
///
/// v4.5: tanpa judul dan tanpa logo - identitas cukup satu baris teks
/// "Asisten edukasi gizi". Permukaan `surface` dengan hairline bawah, tombol
/// tutup tonal 48dp, dan menu ⋮ berisi *Tentang Tanya Gizi* serta *Hapus
/// riwayat chat*.
class ChatHeader extends StatelessWidget {
  const ChatHeader({
    super.key,
    required this.onClose,
    required this.onClearHistory,
    required this.canClear,
    required this.onAbout,
  });

  final VoidCallback onClose;
  final VoidCallback onClearHistory;
  final bool canClear;
  final VoidCallback onAbout;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.outline, width: 1)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.sm,
          AppSpacing.sm,
          AppSpacing.xs,
          AppSpacing.sm,
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: AppStrings.tanyaClose,
              onPressed: onClose,
              style: IconButton.styleFrom(
                backgroundColor: colors.surfaceVariant,
                foregroundColor: colors.textSecondary,
                minimumSize: const Size(48, 48),
                maximumSize: const Size(48, 48),
                padding: EdgeInsets.zero,
              ),
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  AppStrings.tanyaHeaderSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            PopupMenuButton<String>(
              tooltip: AppStrings.tanyaMenuSemantics,
              icon: Icon(Icons.more_vert_rounded, color: colors.textSecondary),
              onSelected: (value) {
                if (value == 'about') {
                  onAbout();
                } else if (value == 'clear') {
                  onClearHistory();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem<String>(
                  value: 'about',
                  child: _MenuRow(
                    icon: Icons.info_outline_rounded,
                    label: AppStrings.tanyaAboutTitle,
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: 'clear',
                  enabled: canClear,
                  child: const _MenuRow(
                    icon: Icons.delete_outline_rounded,
                    label: AppStrings.tanyaDeleteHistory,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu baris menu dengan ikon tonal kecil dan label yang tidak terpotong
/// pada text scale 1,3.
class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: colors.textSecondary),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.label.copyWith(color: colors.textPrimary),
          ),
        ),
      ],
    );
  }
}
