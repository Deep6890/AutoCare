import 'package:flutter/material.dart';

import 'package:app/features/auth/models/app_user.dart';
import 'package:app/features/auth/models/organization.dart';
import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../layouts/dashboard_metrics_layout.dart';
import '../layouts/dashboard_quick_actions_layout.dart';
import '../models/dashboard_metrics.dart';

/// Main Screen 1: Dashboard displaying five live SQLite-derived metrics.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.metrics,
    required this.organization,
    required this.currentUser,
    required this.isLoading,
    this.errorMessage,
    required this.onRefresh,
    required this.onLogout,
    required this.onOpenVehicles,
    required this.onOpenBooking,
    required this.onOpenHistory,
    required this.onOpenCatalogue,
    required this.onOpenSettings,
  });

  final DashboardMetrics metrics;
  final Organization organization;
  final AppUser currentUser;
  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onLogout;
  final VoidCallback onOpenVehicles;
  final VoidCallback onOpenBooking;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenCatalogue;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
          vertical: AppSpacing.s16,
        ),
        children: <Widget>[
          AppScreenHeader(
            title: organization.name,
            subtitle: '${currentUser.name} (${currentUser.role.label})',
            actions: <Widget>[
              AppCircleIconButton(
                icon: Icons.refresh_rounded,
                tooltip: 'Refresh dashboard',
                onPressed: isLoading ? null : () => onRefresh(),
              ),
              AppCircleIconButton(
                icon: Icons.settings_outlined,
                tooltip: 'Settings',
                onPressed: onOpenSettings,
              ),
              AppCircleIconButton(
                icon: Icons.logout_rounded,
                tooltip: 'Logout',
                onPressed: () => onLogout(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          Text.rich(
            TextSpan(
              text: 'Service ',
              style: AppTypography.mainScreenHeading.copyWith(
                color: colors.onSurface,
              ),
              children: <InlineSpan>[
                TextSpan(
                  text: 'Overview',
                  style: AppTypography.mainScreenHeading.copyWith(
                    color: AppColors.accentText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (errorMessage != null)
            AppInfoPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Unable to load dashboard metrics',
                    style: AppTypography.sectionHeading.copyWith(
                      color: colors.error,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    errorMessage!,
                    style: AppTypography.metadata.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  AppPrimaryButton(
                    label: 'Retry',
                    icon: Icons.refresh_rounded,
                    onPressed: () => onRefresh(),
                  ),
                ],
              ),
            )
          else
            DashboardMetricsLayout(
              metrics: metrics,
              onNavigateVehicles: onOpenVehicles,
              onNavigateHistory: onOpenHistory,
            ),
          const SizedBox(height: AppSpacing.sectionGap),
          DashboardQuickActionsLayout(
            onOpenVehicles: onOpenVehicles,
            onOpenBooking: onOpenBooking,
            onOpenHistory: onOpenHistory,
            onOpenCatalogue: onOpenCatalogue,
          ),
        ],
      ),
    );
  }
}
