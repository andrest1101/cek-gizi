import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/meals/domain/entities/food_log.dart';
import 'package:cekgizi/features/meals/presentation/providers/meals_providers.dart';
import 'package:cekgizi/features/meals/presentation/widgets/food_group_logo.dart';

/// Daftar catatan makan dengan aksi hapus + urungkan. Dipakai di hari ini dan
/// riwayat agar perilaku hapus selalu sama.
class FoodLogList extends ConsumerWidget {
  const FoodLogList({
    super.key,
    required this.logs,
    required this.childId,
    this.showDividers = false,
  });

  final List<FoodLog> logs;
  final String childId;
  final bool showDividers;

  Future<void> _deleteWithUndo(
    BuildContext context,
    WidgetRef ref,
    FoodLog log,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final notifier = ref.read(foodLogsProvider(childId).notifier);
    try {
      await notifier.deleteLog(log.id);
      messenger?.showSnackBar(
        SnackBar(
          content: const Text(AppStrings.makanLogDeleted),
          action: SnackBarAction(
            label: AppStrings.makanUndoAction,
            onPressed: () => notifier.restoreLog(log),
          ),
        ),
      );
    } catch (_) {
      messenger?.showSnackBar(
        const SnackBar(content: Text(AppStrings.makanSaveError)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppTheme.colorsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < logs.length; index++) ...[
          FoodLogRow(
            log: logs[index],
            onDelete: () => _deleteWithUndo(context, ref, logs[index]),
          ),
          if (showDividers && index < logs.length - 1)
            Divider(height: 1, color: colors.outline),
        ],
      ],
    );
  }
}

/// Satu baris catatan: ikon kelompok, nama item, jam, dan tombol hapus.
class FoodLogRow extends StatelessWidget {
  const FoodLogRow({super.key, required this.log, required this.onDelete});

  final FoodLog log;
  final VoidCallback onDelete;

  String _time(DateTime dateTime) {
    final local = dateTime.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}.'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  (IconData, String) _mealLabel() => switch (log.mealType) {
    MealType.breakfast => (Icons.wb_sunny_outlined, AppStrings.mealBreakfast),
    MealType.lunch => (Icons.wb_sunny_rounded, AppStrings.mealLunch),
    MealType.dinner => (Icons.nightlight_outlined, AppStrings.mealDinner),
    MealType.snack => (Icons.cookie_outlined, AppStrings.mealSnack),
  };

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final (mealIcon, mealLabel) = _mealLabel();

    return Dismissible(
      key: ValueKey('log-${log.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: colors.statusAlert.withValues(alpha: 0.14),
        child: Icon(Icons.delete_rounded, color: colors.statusAlert),
      ),
      onDismissed: (_) => onDelete(),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        minLeadingWidth: 0,
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: log.groups.length == 1
                ? FoodGroupLogo(code: log.groups.first, size: 40)
                : Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 0,
                    runSpacing: 0,
                    children: [
                      for (final code in log.groups.take(4))
                        FoodGroupLogo(code: code, size: 21),
                    ],
                  ),
          ),
        ),
        title: Text(
          log.items.map((item) => item.name).join(', '),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.body.copyWith(color: colors.textPrimary),
        ),
        subtitle: Row(
          children: [
            Icon(mealIcon, size: 14, color: colors.primary),
            const SizedBox(width: 4),
            Text(
              mealLabel,
              style: AppTextStyles.label.copyWith(color: colors.primary),
            ),
            const SizedBox(width: 8),
            Text(
              _time(log.eatenAt),
              style: AppTextStyles.label.copyWith(
                color: colors.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        trailing: IconButton(
          tooltip: AppStrings.makanDeleteLog,
          onPressed: onDelete,
          icon: Icon(Icons.delete_outline_rounded, color: colors.textSecondary),
        ),
      ),
    );
  }
}
