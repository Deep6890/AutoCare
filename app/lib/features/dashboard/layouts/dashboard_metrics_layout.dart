import 'package:flutter/material.dart';

import 'package:app/core/utils/currency_formatter.dart';
import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../models/dashboard_metrics.dart';
import '../widgets/dashboard_metric_card.dart';

/// Layout composing the revenue hero card and four operational metric cards.
class DashboardMetricsLayout extends StatelessWidget {
  const DashboardMetricsLayout({
    super.key,
    required this.metrics,
    required this.onNavigateVehicles,
    required this.onNavigateHistory,
  });

  final DashboardMetrics metrics;
  final VoidCallback onNavigateVehicles;
  final VoidCallback onNavigateHistory;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppFeatureCard(
          onTap: onNavigateHistory,
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Total Revenue Collected',
                      style: AppTypography.sectionHeading.copyWith(
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Text(
                      CurrencyFormatter.formatInr(
                        metrics.totalRevenueCollected,
                      ),
                      style: AppTypography.mainScreenHeading.copyWith(
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      'Paid billing records total',
                      style: AppTypography.metadata.copyWith(
                        color: AppColors.primaryText.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              const Icon(
                Icons.currency_rupee_rounded,
                size: AppSpacing.s32,
                color: AppColors.primaryText,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        Row(
          children: <Widget>[
            Expanded(
              child: DashboardMetricCard(
                label: 'Registered Vehicles',
                value: metrics.totalVehicles.toString(),
                icon: Icons.directions_car_outlined,
                onTap: onNavigateVehicles,
              ),
            ),
            const SizedBox(width: AppSpacing.controlGap),
            Expanded(
              child: DashboardMetricCard(
                label: 'Total Requests',
                value: metrics.totalServiceRequests.toString(),
                icon: Icons.assignment_outlined,
                onTap: onNavigateHistory,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.controlGap),
        Row(
          children: <Widget>[
            Expanded(
              child: DashboardMetricCard(
                label: 'Pending Requests',
                value: metrics.pendingServiceRequests.toString(),
                icon: Icons.pending_actions_outlined,
                onTap: onNavigateHistory,
              ),
            ),
            const SizedBox(width: AppSpacing.controlGap),
            Expanded(
              child: DashboardMetricCard(
                label: 'Completed Requests',
                value: metrics.completedServiceRequests.toString(),
                icon: Icons.check_circle_outline,
                onTap: onNavigateHistory,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
