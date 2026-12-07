import 'package:flutter/material.dart';

import 'package:app/features/auth/models/app_user.dart';
import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../models/activity_log.dart';
import '../services/activity_service.dart';
import 'activity_log_tile.dart';

/// Modal sheet displaying organization-wide activity logs for authorized users.
class ActivityLogSheet extends StatefulWidget {
  const ActivityLogSheet({
    super.key,
    required this.activityService,
    required this.currentUser,
  });

  final ActivityService activityService;
  final AppUser currentUser;

  @override
  State<ActivityLogSheet> createState() => _ActivityLogSheetState();
}

class _ActivityLogSheetState extends State<ActivityLogSheet> {
  List<ActivityLog> _logs = const <ActivityLog>[];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final List<ActivityLog> items =
          await widget.activityService.getOrganizationLogs(widget.currentUser);
      if (mounted) {
        setState(() {
          _logs = items;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('StateError: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.screenHorizontal,
        right: AppSpacing.screenHorizontal,
        top: AppSpacing.s20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.s24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Activity Logs',
                  style: AppTypography.cardHeading.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
              AppCircleIconButton(
                icon: Icons.refresh_rounded,
                tooltip: 'Refresh logs',
                onPressed: _isLoading ? null : _loadLogs,
              ),
              const SizedBox(width: AppSpacing.s8),
              AppCircleIconButton(
                icon: Icons.close_rounded,
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            AppInfoPanel(
              child: Text(
                _error!,
                style: AppTypography.bodyText.copyWith(color: colors.error),
              ),
            )
          else if (_logs.isEmpty)
            AppInfoPanel(
              child: Text(
                'No activity recorded yet.',
                style: AppTypography.bodyText.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 440),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _logs.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.s8),
                itemBuilder: (BuildContext context, int index) {
                  return ActivityLogTile(log: _logs[index]);
                },
              ),
            ),
        ],
      ),
    );
  }
}
