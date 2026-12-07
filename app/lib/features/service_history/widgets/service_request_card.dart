import 'package:flutter/material.dart';

import 'package:app/core/utils/currency_formatter.dart';
import 'package:app/features/service_booking/models/payment_status.dart';
import 'package:app/features/service_booking/models/service_booking.dart';
import 'package:app/features/service_booking/models/service_booking_item.dart';
import 'package:app/features/service_booking/models/service_status.dart';
import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';

/// Atomic card displaying a service booking or historical record with optional
/// independent Mark as Paid and Mark Completed actions.
class ServiceRequestCard extends StatelessWidget {
  const ServiceRequestCard({
    super.key,
    required this.booking,
    required this.onTap,
    this.onMarkPaid,
    this.onMarkCompleted,
  });

  final ServiceBooking booking;
  final VoidCallback onTap;
  final VoidCallback? onMarkPaid;
  final VoidCallback? onMarkCompleted;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String serviceNames = booking.items
        .map((ServiceBookingItem item) => item.serviceName)
        .join(', ');
    final bool isCompleted = booking.serviceStatus == ServiceStatus.delivered;
    final bool isUnpaid = booking.paymentStatus == PaymentStatus.unpaid;

    return AppInfoPanel(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  booking.vehicleNumber,
                  style: AppTypography.sectionHeading.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
              Text(
                CurrencyFormatter.formatInr(booking.totalAmount),
                style: AppTypography.sectionHeading.copyWith(
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            booking.customerName.isNotEmpty
                ? '${booking.customerName}  •  ${booking.vehicleType.label}'
                : booking.vehicleType.label,
            style: AppTypography.bodyText.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            booking.completedAt != null
                ? 'Booked ${booking.bookingDate}  •  Completed ${booking.completedAt}'
                : 'Booked ${booking.bookingDate}  •  Due ${booking.expectedDeliveryDate}',
            style: AppTypography.metadata.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          if (serviceNames.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.s8),
            Text(
              serviceNames,
              style: AppTypography.bodyText.copyWith(color: colors.onSurface),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: AppSpacing.s12),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              AppStatusBadge(
                label: isCompleted ? 'Completed' : booking.serviceStatus.label,
                emphasized: isCompleted,
                accent: !isCompleted,
              ),
              AppStatusBadge(
                label: booking.paymentStatus.label,
                emphasized: !isUnpaid,
              ),
              if (booking.isAmountAdjusted)
                const AppStatusBadge(label: 'Adjusted'),
            ],
          ),
          if ((isUnpaid && onMarkPaid != null) ||
              (!isCompleted && onMarkCompleted != null)) ...<Widget>[
            const SizedBox(height: AppSpacing.s12),
            Row(
              children: <Widget>[
                if (isUnpaid && onMarkPaid != null)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onMarkPaid,
                      icon: const Icon(
                        Icons.payments_outlined,
                        size: AppDimensions.iconSize,
                      ),
                      label: const Text('Mark Paid'),
                    ),
                  ),
                if (isUnpaid &&
                    onMarkPaid != null &&
                    !isCompleted &&
                    onMarkCompleted != null)
                  const SizedBox(width: AppSpacing.s8),
                if (!isCompleted && onMarkCompleted != null)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onMarkCompleted,
                      icon: const Icon(
                        Icons.check_circle_outline,
                        size: AppDimensions.iconSize,
                      ),
                      label: const Text('Complete'),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
