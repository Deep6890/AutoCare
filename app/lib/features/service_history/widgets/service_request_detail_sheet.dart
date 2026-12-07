import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:app/core/utils/currency_formatter.dart';
import 'package:app/features/activity/models/activity_log.dart';
import 'package:app/features/activity/widgets/activity_log_tile.dart';
import 'package:app/features/auth/models/app_user.dart';
import 'package:app/features/service_booking/models/payment_status.dart';
import 'package:app/features/service_booking/models/service_booking.dart';
import 'package:app/features/service_booking/models/service_booking_item.dart';
import 'package:app/features/service_booking/models/service_status.dart';
import 'package:app/features/service_booking/widgets/billing_summary_card.dart';
import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';

/// Detail modal sheet for inspecting historical services, adjusting bill amount,
/// marking payment as Paid, updating service progress, marking completed, and
/// viewing traceable service-level activity history.
class ServiceRequestDetailSheet extends StatefulWidget {
  const ServiceRequestDetailSheet({
    super.key,
    required this.booking,
    required this.currentUser,
    required this.loadActivityLogs,
    required this.onServiceStatusChanged,
    required this.onMarkPaid,
    required this.onAdjustAmount,
    this.onDeleteRecord,
  });

  final ServiceBooking booking;
  final AppUser currentUser;
  final Future<List<ActivityLog>> Function() loadActivityLogs;
  final Future<void> Function(ServiceStatus status) onServiceStatusChanged;
  final Future<void> Function() onMarkPaid;
  final Future<void> Function(double newAmount) onAdjustAmount;
  final Future<void> Function()? onDeleteRecord;

  @override
  State<ServiceRequestDetailSheet> createState() =>
      _ServiceRequestDetailSheetState();
}

class _ServiceRequestDetailSheetState extends State<ServiceRequestDetailSheet> {
  late ServiceBooking _booking;
  late final TextEditingController _amountController;
  List<ActivityLog> _activityLogs = const <ActivityLog>[];
  bool _isActivityLoading = true;
  bool _isUpdating = false;
  String? _feedback;

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;
    _amountController = TextEditingController(
      text: _booking.totalAmount.toStringAsFixed(2),
    );
    _refreshActivityLogs();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _refreshActivityLogs() async {
    setState(() {
      _isActivityLoading = true;
    });
    try {
      final List<ActivityLog> logs = await widget.loadActivityLogs();
      if (mounted) {
        setState(() {
          _activityLogs = logs;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isActivityLoading = false;
        });
      }
    }
  }

  Future<void> _setServiceStatus(ServiceStatus status) async {
    if (_isUpdating || status == _booking.serviceStatus) {
      return;
    }
    setState(() {
      _isUpdating = true;
      _feedback = null;
    });
    try {
      await widget.onServiceStatusChanged(status);
      if (mounted) {
        setState(() {
          _booking = _booking.copyWith(
            serviceStatus: status,
            completedAt:
                status == ServiceStatus.delivered ? _todayIsoDate() : null,
            clearCompletedAt: status != ServiceStatus.delivered,
          );
          _feedback = status == ServiceStatus.delivered
              ? 'Service marked Completed and moved to Service History.'
              : 'Service status updated to ${status.label}.';
        });
        await _refreshActivityLogs();
      }
    } on StateError catch (e) {
      if (mounted) {
        setState(() {
          _feedback = e.message;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  Future<void> _markAsPaid() async {
    if (_isUpdating || _booking.paymentStatus == PaymentStatus.paid) {
      return;
    }
    setState(() {
      _isUpdating = true;
      _feedback = null;
    });
    try {
      await widget.onMarkPaid();
      if (mounted) {
        setState(() {
          _booking = _booking.copyWith(paymentStatus: PaymentStatus.paid);
          _feedback = 'Marked as Paid. Dashboard revenue updated.';
        });
        await _refreshActivityLogs();
      }
    } on StateError catch (e) {
      if (mounted) {
        setState(() {
          _feedback = e.message;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  Future<void> _applyAdjustedAmount() async {
    final double? parsed = double.tryParse(_amountController.text.trim());
    if (parsed == null || parsed < 0) {
      setState(() {
        _feedback = 'Enter a valid non-negative bill amount.';
      });
      return;
    }

    setState(() {
      _isUpdating = true;
      _feedback = null;
    });
    try {
      await widget.onAdjustAmount(parsed);
      if (mounted) {
        setState(() {
          _booking = _booking.copyWith(
            totalAmount: (parsed * 100).roundToDouble() / 100.0,
            isAmountAdjusted: true,
          );
          _feedback = 'Final bill amount updated.';
        });
        await _refreshActivityLogs();
      }
    } on StateError catch (e) {
      if (mounted) {
        setState(() {
          _feedback = e.message;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  Future<void> _confirmDelete() async {
    final Future<void> Function()? onDelete = widget.onDeleteRecord;
    if (onDelete == null || _isUpdating) {
      return;
    }
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete History Record'),
          content: Text(
            'Permanently delete the completed service record for ${_booking.vehicleNumber}?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) {
      return;
    }
    await onDelete();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  String _todayIsoDate() {
    final DateTime now = DateTime.now();
    final String month = now.month.toString().padLeft(2, '0');
    final String day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isPaid = _booking.paymentStatus == PaymentStatus.paid;
    final bool isCompleted = _booking.serviceStatus == ServiceStatus.delivered;
    final bool canUpdateStatus =
        widget.currentUser.isFounder ||
        widget.currentUser.permissions.canUpdateServiceStatus;
    final bool canModifyBilling =
        widget.currentUser.isFounder ||
        widget.currentUser.permissions.canModifyBilling;
    final bool canDelete =
        widget.currentUser.isFounder ||
        widget.currentUser.permissions.canDeleteRecords;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.screenHorizontal,
        right: AppSpacing.screenHorizontal,
        top: AppSpacing.s20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.s24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        _booking.vehicleNumber,
                        style: AppTypography.cardHeading.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        '${_booking.customerName.isNotEmpty ? '${_booking.customerName} • ' : ''}${_booking.vehicleType.label}',
                        style: AppTypography.bodyText.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        _booking.completedAt != null
                            ? 'Booked ${_booking.bookingDate}  •  Completed ${_booking.completedAt}'
                            : 'Booked ${_booking.bookingDate}  •  Due ${_booking.expectedDeliveryDate}',
                        style: AppTypography.metadata.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                AppCircleIconButton(
                  icon: Icons.close_rounded,
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),
            AppInfoPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Selected Services (Historical Prices)',
                    style: AppTypography.sectionHeading.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  for (final ServiceBookingItem item in _booking.items) ...<Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            item.serviceName,
                            style: AppTypography.bodyText.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                        Text(
                          CurrencyFormatter.formatInr(item.unitPrice),
                          style: AppTypography.buttonLabel.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            BillingSummaryCard(billing: _booking.billingBreakdown),
            if (!isPaid && canModifyBilling) ...<Widget>[
              const SizedBox(height: AppSpacing.s16),
              AppInfoPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Adjust Final Bill Amount',
                      style: AppTypography.buttonLabel.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: TextField(
                            controller: _amountController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d{0,2}'),
                              ),
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Final Payable (₹)',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        FilledButton(
                          onPressed: _isUpdating ? null : _applyAdjustedAmount,
                          child: const Text('Update'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s16),
            Text(
              'Payment Status',
              style: AppTypography.buttonLabel.copyWith(color: colors.onSurface),
            ),
            const SizedBox(height: AppSpacing.s8),
            if (isPaid)
              const Align(
                alignment: Alignment.centerLeft,
                child: AppStatusBadge(
                  label: 'Paid — Payment Recorded',
                  emphasized: true,
                ),
              )
            else if (canModifyBilling)
              AppPrimaryButton(
                label: _isUpdating ? 'Updating...' : 'Mark as Paid',
                icon: Icons.payments_outlined,
                onPressed: _isUpdating ? null : _markAsPaid,
              )
            else
              const Align(
                alignment: Alignment.centerLeft,
                child: AppStatusBadge(label: 'Unpaid (Billing Restricted)'),
              ),
            if (canUpdateStatus) ...<Widget>[
              const SizedBox(height: AppSpacing.s16),
              Text(
                'Service Progress & Completion',
                style: AppTypography.buttonLabel.copyWith(
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: <Widget>[
                  for (final ServiceStatus status in ServiceStatus.values)
                    AppCategoryChip(
                      label: status == ServiceStatus.delivered
                          ? 'Completed'
                          : status.label,
                      selected: _booking.serviceStatus == status,
                      onTap: () => _setServiceStatus(status),
                    ),
                ],
              ),
              if (!isCompleted) ...<Widget>[
                const SizedBox(height: AppSpacing.s12),
                AppPrimaryButton(
                  label: 'Mark Service Completed',
                  icon: Icons.check_circle_outline,
                  isSecondary: true,
                  onPressed: _isUpdating
                      ? null
                      : () => _setServiceStatus(ServiceStatus.delivered),
                ),
              ],
            ],
            if (_feedback != null) ...<Widget>[
              const SizedBox(height: AppSpacing.s12),
              Text(
                _feedback!,
                style: AppTypography.bodyText.copyWith(
                  color: AppColors.accentText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s16),
            AppInfoPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Service Activity History',
                    style: AppTypography.sectionHeading.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  if (_isActivityLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (_activityLogs.isEmpty)
                    Text(
                      'No activity recorded for this booking yet.',
                      style: AppTypography.metadata.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    )
                  else
                    Column(
                      children: <Widget>[
                        for (int i = 0; i < _activityLogs.length; i++) ...<Widget>[
                          if (i > 0) const SizedBox(height: AppSpacing.s8),
                          ActivityLogTile(log: _activityLogs[i]),
                        ],
                      ],
                    ),
                ],
              ),
            ),
            if (isCompleted && canDelete && widget.onDeleteRecord != null) ...<Widget>[
              const SizedBox(height: AppSpacing.s16),
              TextButton.icon(
                onPressed: _isUpdating ? null : _confirmDelete,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: colors.error,
                  size: AppDimensions.iconSize,
                ),
                label: Text(
                  'Delete History Record',
                  style: AppTypography.buttonLabel.copyWith(color: colors.error),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
