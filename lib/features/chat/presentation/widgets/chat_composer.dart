import 'package:flutter/material.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_surfaces.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';

/// Kotak tulis Tanya Gizi (v4.3) sebagai kartu mengambang di atas latar.
///
/// Baris konteks (anak + sisa kuota) memberi tahu siapa yang sedang dibantu
/// tanpa memakan ruang percakapan. Kuota hanya informasi tampilan; penentu
/// sesungguhnya tetap server, jadi input tidak dikunci saat kuota 0.
/// Tombol hapus teks muncul saat kolom terisi agar pesan tidak perlu
/// dihapus manual satu per satu.
class ChatComposer extends StatelessWidget {
  const ChatComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.canSend,
    required this.onSend,
    this.childLabel,
    this.quotaText,
    this.quotaLow = false,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool canSend;
  final VoidCallback onSend;
  final String? childLabel;
  final String? quotaText;

  /// true = sisa kuota tinggal sedikit; pil memakai nada perhatian + ikon.
  final bool quotaLow;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final hasContext = childLabel != null || quotaText != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        0,
        AppSpacing.screenPadding,
        AppSpacing.sm,
      ),
      child: DecoratedBox(
        decoration: AppSurfaces.card(context, radius: AppRadius.card + 4),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasContext) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xs,
                    0,
                    AppSpacing.xs,
                    AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      if (childLabel != null)
                        Expanded(
                          flex: 3,
                          child: Row(
                            children: [
                              Icon(
                                Icons.child_care_rounded,
                                size: 16,
                                color: colors.textSecondary,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  childLabel!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.label.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (quotaText != null) ...[
                        if (childLabel != null)
                          const SizedBox(width: AppSpacing.sm),
                        Flexible(
                          flex: 2,
                          child: _QuotaPill(text: quotaText!, low: quotaLow),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: controller,
                      builder: (context, value, child) {
                        final hasText = value.text.isNotEmpty;
                        return Container(
                          decoration: BoxDecoration(
                            color: colors.surfaceVariant,
                            borderRadius: BorderRadius.circular(AppRadius.card),
                          ),
                          padding: EdgeInsets.only(
                            left: AppSpacing.lg,
                            right: hasText ? 0 : AppSpacing.xs,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Semantics(
                                  label: AppStrings.tanyaInputSemantics,
                                  textField: true,
                                  child: TextField(
                                    controller: controller,
                                    focusNode: focusNode,
                                    minLines: 1,
                                    maxLines: 5,
                                    keyboardType: TextInputType.multiline,
                                    textInputAction: TextInputAction.send,
                                    textCapitalization:
                                        TextCapitalization.sentences,
                                    onSubmitted: (_) =>
                                        canSend ? onSend() : null,
                                    style: AppTextStyles.body.copyWith(
                                      color: colors.textPrimary,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: AppStrings.tanyaInputHint,
                                      hintStyle: AppTextStyles.bodySmall
                                          .copyWith(
                                            color: colors.textSecondary,
                                          ),
                                      filled: false,
                                      isDense: true,
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: AppSpacing.md,
                                          ),
                                    ),
                                  ),
                                ),
                              ),
                              if (hasText)
                                IconButton(
                                  tooltip: AppStrings.tanyaInputClear,
                                  onPressed: () {
                                    controller.clear();
                                    focusNode.requestFocus();
                                  },
                                  style: IconButton.styleFrom(
                                    foregroundColor: colors.textSecondary,
                                    minimumSize: const Size(48, 48),
                                    maximumSize: const Size(48, 48),
                                    padding: EdgeInsets.zero,
                                  ),
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      disabledBackgroundColor: colors.surfaceVariant,
                      disabledForegroundColor: colors.textSecondary,
                      minimumSize: const Size(48, 48),
                      maximumSize: const Size(48, 48),
                    ),
                    onPressed: canSend ? onSend : null,
                    tooltip: AppStrings.tanyaSendSemantics,
                    icon: const Icon(Icons.arrow_upward_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pil sisa kuota. Saat hampir habis, nada berubah dan ikonnya peringatan —
/// status tidak pernah hanya warna.
class _QuotaPill extends StatelessWidget {
  const _QuotaPill({required this.text, required this.low});

  final String text;
  final bool low;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final background = low ? colors.accentContainer : colors.primaryContainer;
    final foreground = low ? colors.onAccentContainer : colors.textPrimary;
    final iconColor = low ? colors.onAccentContainer : colors.primary;

    return Semantics(
      label: '${AppStrings.tanyaQuotaSemantics}: $text',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              low ? Icons.warning_amber_rounded : Icons.hourglass_empty_rounded,
              size: 14,
              color: iconColor,
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.label.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
