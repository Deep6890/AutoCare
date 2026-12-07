import 'package:flutter/material.dart';

import 'package:app/theme/theme.dart';
import '../models/activity_log.dart';

/// Atomic activity log entry displaying action, responsible user, values, and time.
class ActivityLogTile extends StatelessWidget {
  const ActivityLogTile({
    super.key,
    required this.log,
  });

  final ActivityLog log;

  String _formatTimestamp(String iso) {
    final DateTime? parsed = DateTime.tryParse(iso);
    if (parsed == null) {
      return iso;
    }
    final String month = parsed.month.toString().padLeft(2, '0');
    final String day = parsed.day.toString().padLeft(2, '0');
    final String hour = parsed.hour.toString().padLeft(2, '0');
    final String minute = parsed.minute.toString().padLeft(2, '0');
    return '${parsed.year}-$month-$day $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String transition;
    if (log.previousValue != null &&
        log.previousValue!.isNotEmpty &&
        log.newValue != null &&
        log.newValue!.isNotEmpty) {
      transition = '${log.previousValue} → ${log.newValue}';
    } else if (log.newValue != null && log.newValue!.isNotEmpty) {
      transition = log.newValue!;
    } else if (log.previousValue != null && log.previousValue!.isNotEmpty) {
      transition = log.previousValue!;
    } else {
      transition = '';
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: AppRadius.panel,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  log.actionType,
                  style: AppTypography.buttonLabel.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
              Text(
                _formatTimestamp(log.createdAt),
                style: AppTypography.metadata.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            'By ${log.userName} (${log.userRole})',
            style: AppTypography.metadata.copyWith(
              color: AppColors.accentText,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (transition.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.s4),
            Text(
              transition,
              style: AppTypography.metadata.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
