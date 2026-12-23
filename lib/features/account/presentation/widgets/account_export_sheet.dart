import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/account/domain/entities/export_document.dart';
import 'package:cekgizi/features/account/presentation/providers/export_providers.dart';

/// Buka sheet ekspor data (JSON/Excel/CSV) lalu share sheet sistem.
Future<void> showExportSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _ExportSheet(),
  );
}

class _ExportSheet extends ConsumerStatefulWidget {
  const _ExportSheet();

  @override
  ConsumerState<_ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends ConsumerState<_ExportSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(exportProvider.notifier).reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final state = ref.watch(exportProvider);
    final notifier = ref.read(exportProvider.notifier);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.md,
          AppSpacing.screenPadding,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.outline,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.accountExportSheetTitle,
                    style: AppTextStyles.titleLarge.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: AppStrings.accountReferenceClose,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppStrings.accountExportSheetBody,
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppStrings.accountExportIncludes,
              style: AppTextStyles.label.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w400,
                height: 1.45,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppStrings.deviceDataExportHint,
              style: AppTextStyles.label.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w400,
                height: 1.45,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _FormatOption(
              format: ExportFormat.json,
              selected: state.format == ExportFormat.json,
              title: AppStrings.accountExportFormatJson,
              body: AppStrings.accountExportFormatJsonBody,
              onTap: state.busy
                  ? null
                  : () => notifier.selectFormat(ExportFormat.json),
            ),
            const SizedBox(height: AppSpacing.sm),
            _FormatOption(
              format: ExportFormat.xlsx,
              selected: state.format == ExportFormat.xlsx,
              title: AppStrings.accountExportFormatXlsx,
              body: AppStrings.accountExportFormatXlsxBody,
              onTap: state.busy
                  ? null
                  : () => notifier.selectFormat(ExportFormat.xlsx),
            ),
            const SizedBox(height: AppSpacing.sm),
            _FormatOption(
              format: ExportFormat.csv,
              selected: state.format == ExportFormat.csv,
              title: AppStrings.accountExportFormatCsv,
              body: AppStrings.accountExportFormatCsvBody,
              onTap: state.busy
                  ? null
                  : () => notifier.selectFormat(ExportFormat.csv),
            ),
            if (state.phase == ExportPhase.error) ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 18,
                    color: colors.statusAlert,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      AppStrings.accountExportError,
                      style: AppTextStyles.label.copyWith(
                        color: colors.statusAlert,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (state.phase == ExportPhase.empty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                AppStrings.accountExportEmpty,
                style: AppTextStyles.label.copyWith(
                  color: colors.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              key: const Key('export-share-button'),
              onPressed: state.busy
                  ? null
                  : () => _run(context, notifier, state.format),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              icon: state.busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.ios_share_rounded, size: 20),
              label: Text(
                state.busy
                    ? AppStrings.accountExportWorking
                    : AppStrings.accountExportAction,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _run(
    BuildContext context,
    ExportNotifier notifier,
    ExportFormat format,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await notifier.export(format);
    if (!mounted) return;
    final phase = ref.read(exportProvider).phase;
    if (phase == ExportPhase.done) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.accountExportSuccess)),
      );
      navigator.pop();
    }
  }
}

class _FormatOption extends StatelessWidget {
  const _FormatOption({
    required this.format,
    required this.selected,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final ExportFormat format;
  final bool selected;
  final String title;
  final String body;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    return Semantics(
      button: true,
      selected: selected,
      label: '$title. $body',
      child: Material(
        color: selected ? colors.primaryContainer : colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: InkWell(
          key: Key('export-format-${format.name}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.control),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.control),
              border: Border.all(
                color: selected ? colors.primary : colors.outline,
                width: selected ? 1.5 : 1,
              ),
            ),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? colors.primary : colors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.body.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        body,
                        style: AppTextStyles.label.copyWith(
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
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
