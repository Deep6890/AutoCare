import 'package:flutter/material.dart';

import 'package:app/core/utils/currency_formatter.dart';
import 'package:app/features/vehicles/models/vehicle.dart';
import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../models/service_booking.dart';
import '../models/service_booking_item.dart';

/// Read-only panel showing selected vehicle details and its previous bookings.
class VehiclePreviousHistoryPanel extends StatelessWidget {
  const VehiclePreviousHistoryPanel({
    super.key,
    required this.vehicle,
    required this.previousBookings,
    required this.isLoading,
  });

  final Vehicle vehicle;
  final List<ServiceBooking> previousBookings;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return AppInfoPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Selected Vehicle: ${vehicle.registrationNumber}',
                  style: AppTypography.sectionHeading.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
              AppStatusBadge(label: vehicle.vehicleType.label, accent: true),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            '${vehicle.brand} ${vehicle.model} (${vehicle.fuelType.label})  •  ${vehicle.customerName} (${vehicle.contactNumber})',
            style: AppTypography.metadata.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          Divider(color: colors.outline, height: 1),
          const SizedBox(height: AppSpacing.s12),
          Text(
            'Previous Service Bookings (Read-Only)',
            style: AppTypography.buttonLabel.copyWith(color: colors.onSurface),
          ),
          const SizedBox(height: AppSpacing.s8),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s8),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (previousBookings.isEmpty)
            Text(
              'No previous service bookings for this vehicle.',
              style: AppTypography.metadata.copyWith(
                color: colors.onSurfaceVariant,
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int i = 0; i < previousBookings.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(height: AppSpacing.s8),
                  _ReadOnlyBookingRow(booking: previousBookings[i]),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _ReadOnlyBookingRow extends StatelessWidget {
  const _ReadOnlyBookingRow({required this.booking});

  final ServiceBooking booking;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String serviceNames = booking.items
        .map((ServiceBookingItem item) => item.serviceName)
        .join(', ');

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
                  'Booked ${booking.bookingDate}',
                  style: AppTypography.buttonLabel.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
              Text(
                CurrencyFormatter.formatInr(booking.totalAmount),
                style: AppTypography.buttonLabel.copyWith(
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
          if (serviceNames.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.s4),
            Text(
              serviceNames,
              style: AppTypography.metadata.copyWith(
                color: colors.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: AppSpacing.s8),
          Row(
            children: <Widget>[
              AppStatusBadge(label: booking.serviceStatus.label, accent: true),
              const SizedBox(width: AppSpacing.s8),
              AppStatusBadge(label: booking.paymentStatus.label),
              if (booking.completedAt != null) ...<Widget>[
                const SizedBox(width: AppSpacing.s8),
                Flexible(
                  child: Text(
                    'Done ${booking.completedAt}',
                    style: AppTypography.metadata.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
