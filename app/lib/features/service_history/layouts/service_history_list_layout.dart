import 'package:flutter/material.dart';

import 'package:app/features/service_booking/models/service_booking.dart';
import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../widgets/service_request_card.dart';

/// Layout composing the list of billing or history cards.
class ServiceHistoryListLayout extends StatelessWidget {
  const ServiceHistoryListLayout({
    super.key,
    required this.bookings,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.onSelectBooking,
    this.onMarkPaid,
    this.onMarkCompleted,
  });

  final List<ServiceBooking> bookings;
  final String emptyTitle;
  final String emptySubtitle;
  final ValueChanged<ServiceBooking> onSelectBooking;
  final ValueChanged<ServiceBooking>? onMarkPaid;
  final ValueChanged<ServiceBooking>? onMarkCompleted;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    if (bookings.isEmpty) {
      return AppInfoPanel(
        child: Column(
          children: <Widget>[
            Icon(
              Icons.receipt_long_outlined,
              size: AppSpacing.s32,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              emptyTitle,
              style: AppTypography.sectionHeading.copyWith(
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            Text(
              emptySubtitle,
              textAlign: TextAlign.center,
              style: AppTypography.metadata.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: bookings.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.controlGap),
      itemBuilder: (BuildContext context, int index) {
        final ServiceBooking booking = bookings[index];
        return ServiceRequestCard(
          booking: booking,
          onTap: () => onSelectBooking(booking),
          onMarkPaid: onMarkPaid == null ? null : () => onMarkPaid!(booking),
          onMarkCompleted:
              onMarkCompleted == null ? null : () => onMarkCompleted!(booking),
        );
      },
    );
  }
}
