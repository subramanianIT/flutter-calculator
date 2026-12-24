import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/history_controller.dart';
import '../models/calculation_history_item.dart';
import '../theme/calculator_theme.dart';

/// Shows the modern modal bottom sheet displaying saved calculation history.
Future<void> showHistoryBottomSheet({
  required BuildContext context,
  required HistoryController history,
  required ValueChanged<String> onSelectResult,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return AnimatedBuilder(
        animation: history,
        builder: (context, _) {
          final palette = CalculatorTheme.paletteOf(context);
          final maxHeight = MediaQuery.sizeOf(context).height * 0.68;

          return ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.history_rounded,
                          color: palette.accent,
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'History',
                          style: TextStyle(
                            color: palette.displayPrimaryText,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        if (!history.isEmpty)
                          TextButton.icon(
                            key: const Key('clear_history_button'),
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              history.clearAll();
                            },
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: palette.displayErrorText,
                            ),
                            label: Text(
                              'Clear All',
                              style: TextStyle(
                                color: palette.displayErrorText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Divider(color: palette.surfaceBorder, height: 1),
                    const SizedBox(height: 8),
                    if (history.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 44,
                              color: palette.displaySecondaryText.withValues(
                                alpha: 0.55,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No calculations yet',
                              style: TextStyle(
                                color: palette.displayPrimaryText,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Completed expressions will appear here.',
                              style: TextStyle(
                                color: palette.displaySecondaryText,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: history.items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final item = history.items[index];
                            return _HistoryTile(
                              item: item,
                              palette: palette,
                              onTap: () {
                                HapticFeedback.lightImpact();
                                Navigator.of(sheetContext).pop();
                                onSelectResult(item.result);
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.item,
    required this.palette,
    required this.onTap,
  });

  final CalculationHistoryItem item;
  final CalculatorPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.surfaceElevated,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.expression,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.displaySecondaryText,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _formatTimestamp(item.timestamp),
                      style: TextStyle(
                        color: palette.displaySecondaryText.withValues(
                          alpha: 0.72,
                        ),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                item.result,
                style: TextStyle(
                  color: palette.accent,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime dt) {
    final now = DateTime.now();
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    final sameDay =
        now.year == dt.year && now.month == dt.month && now.day == dt.day;
    if (sameDay) {
      return 'Today, $hour:$minute $period';
    }
    return '${dt.day}/${dt.month}/${dt.year} • $hour:$minute $period';
  }
}
