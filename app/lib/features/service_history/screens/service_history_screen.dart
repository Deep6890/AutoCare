import 'package:flutter/material.dart';

import 'package:app/features/auth/models/app_user.dart';
import 'package:app/features/service_booking/models/payment_status.dart';
import 'package:app/features/service_booking/models/service_booking.dart';
import 'package:app/features/service_booking/models/service_status.dart';
import 'package:app/features/vehicles/models/vehicle.dart';
import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../layouts/billing_section_layout.dart';
import '../layouts/history_section_layout.dart';
import '../layouts/service_history_list_layout.dart';
import '../services/service_history_service.dart';
import '../widgets/service_request_detail_sheet.dart';

/// Main Screen 4: Billing & Pending Services + Completed Service History.
class ServiceHistoryScreen extends StatefulWidget {
  const ServiceHistoryScreen({
    super.key,
    required this.currentUser,
    required this.historyService,
    required this.refreshSignal,
    required this.filteredVehicle,
    required this.onClearVehicleFilter,
    required this.onBookingsUpdated,
  });

  final AppUser currentUser;
  final ServiceHistoryService historyService;
  final int refreshSignal;
  final Vehicle? filteredVehicle;
  final VoidCallback onClearVehicleFilter;
  final VoidCallback onBookingsUpdated;

  @override
  State<ServiceHistoryScreen> createState() => _ServiceHistoryScreenState();
}

class _ServiceHistoryScreenState extends State<ServiceHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  bool _showHistoryTab = false;
  BillingFilterMode _billingFilter = BillingFilterMode.pending;
  PaymentStatus? _historyPaymentFilter;
  List<ServiceBooking> _bookings = const <ServiceBooking>[];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.filteredVehicle != null) {
      _showHistoryTab = true;
    }
    _loadBookings();
  }

  @override
  void didUpdateWidget(covariant ServiceHistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filteredVehicle?.id != widget.filteredVehicle?.id &&
        widget.filteredVehicle != null) {
      _showHistoryTab = true;
    }
    if (oldWidget.refreshSignal != widget.refreshSignal ||
        oldWidget.filteredVehicle?.id != widget.filteredVehicle?.id ||
        oldWidget.currentUser.organizationId !=
            widget.currentUser.organizationId) {
      _loadBookings();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final String orgId = widget.currentUser.organizationId;
      final List<ServiceBooking> results;
      if (_showHistoryTab) {
        results = await widget.historyService.getCompletedHistory(
          organizationId: orgId,
          searchVehicleNumber: _searchController.text,
          paymentStatus: _historyPaymentFilter,
          vehicleId: widget.filteredVehicle?.id,
        );
      } else {
        switch (_billingFilter) {
          case BillingFilterMode.pending:
            results = await widget.historyService.getPendingBookings(
              organizationId: orgId,
              searchVehicleNumber: _searchController.text,
            );
          case BillingFilterMode.unpaid:
            results = await widget.historyService.getBillingBookings(
              organizationId: orgId,
              searchVehicleNumber: _searchController.text,
              paymentStatus: PaymentStatus.unpaid,
            );
          case BillingFilterMode.paid:
            results = await widget.historyService.getBillingBookings(
              organizationId: orgId,
              searchVehicleNumber: _searchController.text,
              paymentStatus: PaymentStatus.paid,
            );
          case BillingFilterMode.all:
            results = await widget.historyService.getBillingBookings(
              organizationId: orgId,
              searchVehicleNumber: _searchController.text,
            );
        }
      }
      if (mounted) {
        setState(() {
          _bookings = results;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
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

  Future<void> _markPaid(ServiceBooking booking) async {
    if (booking.id == null || booking.paymentStatus == PaymentStatus.paid) {
      return;
    }
    try {
      await widget.historyService.markAsPaid(
        actor: widget.currentUser,
        bookingId: booking.id!,
      );
      await _loadBookings();
      widget.onBookingsUpdated();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${booking.vehicleNumber} marked as Paid.')),
        );
      }
    } on StateError catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }

  Future<void> _markCompleted(ServiceBooking booking) async {
    if (booking.id == null ||
        booking.serviceStatus == ServiceStatus.delivered) {
      return;
    }
    try {
      await widget.historyService.markAsCompleted(
        actor: widget.currentUser,
        bookingId: booking.id!,
      );
      await _loadBookings();
      widget.onBookingsUpdated();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${booking.vehicleNumber} completed and moved to Service History.',
            ),
          ),
        );
      }
    } on StateError catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }

  Future<void> _openBookingDetails(ServiceBooking booking) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.largeCardValue),
        ),
      ),
      builder: (BuildContext context) {
        return ServiceRequestDetailSheet(
          booking: booking,
          currentUser: widget.currentUser,
          loadActivityLogs: () async {
            if (booking.id == null) {
              return const [];
            }
            return widget.historyService.getBookingActivity(
              organizationId: widget.currentUser.organizationId,
              bookingId: booking.id!,
            );
          },
          onServiceStatusChanged: (ServiceStatus status) async {
            if (booking.id == null) {
              return;
            }
            await widget.historyService.updateServiceStatus(
              actor: widget.currentUser,
              bookingId: booking.id!,
              status: status,
            );
            await _loadBookings();
            widget.onBookingsUpdated();
          },
          onMarkPaid: () async {
            if (booking.id == null) {
              return;
            }
            await widget.historyService.markAsPaid(
              actor: widget.currentUser,
              bookingId: booking.id!,
            );
            await _loadBookings();
            widget.onBookingsUpdated();
          },
          onAdjustAmount: (double newAmount) async {
            if (booking.id == null) {
              return;
            }
            await widget.historyService.updateBillAmount(
              actor: widget.currentUser,
              bookingId: booking.id!,
              amount: newAmount,
            );
            await _loadBookings();
            widget.onBookingsUpdated();
          },
          onDeleteRecord: booking.serviceStatus == ServiceStatus.delivered
              ? () async {
                  if (booking.id == null) {
                    return;
                  }
                  await widget.historyService.deleteHistoryRecord(
                    actor: widget.currentUser,
                    bookingId: booking.id!,
                  );
                  await _loadBookings();
                  widget.onBookingsUpdated();
                }
              : null,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool canModifyBilling =
        widget.currentUser.isFounder ||
        widget.currentUser.permissions.canModifyBilling;
    final bool canUpdateStatus =
        widget.currentUser.isFounder ||
        widget.currentUser.permissions.canUpdateServiceStatus;

    return RefreshIndicator(
      onRefresh: _loadBookings,
      child: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
          vertical: AppSpacing.s16,
        ),
        children: <Widget>[
          AppScreenHeader(
            title: _showHistoryTab ? 'Service History' : 'Billing & Pending',
            subtitle: '${_bookings.length} record(s)',
            actions: <Widget>[
              AppCircleIconButton(
                icon: Icons.refresh_rounded,
                tooltip: 'Refresh records',
                onPressed: _isLoading ? null : _loadBookings,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: <Widget>[
              Expanded(
                child: AppCategoryChip(
                  label: 'Billing & Pending',
                  selected: !_showHistoryTab,
                  onTap: () {
                    if (_showHistoryTab) {
                      setState(() {
                        _showHistoryTab = false;
                      });
                      _loadBookings();
                    }
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: AppCategoryChip(
                  label: 'Service History',
                  selected: _showHistoryTab,
                  onTap: () {
                    if (!_showHistoryTab) {
                      setState(() {
                        _showHistoryTab = true;
                      });
                      _loadBookings();
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          if (_showHistoryTab)
            HistorySectionLayout(
              searchController: _searchController,
              selectedPaymentStatus: _historyPaymentFilter,
              filteredVehicle: widget.filteredVehicle,
              onSearchChanged: (_) => _loadBookings(),
              onPaymentStatusSelected: (PaymentStatus? status) {
                setState(() {
                  _historyPaymentFilter = status;
                });
                _loadBookings();
              },
              onClearVehicleFilter: widget.onClearVehicleFilter,
            )
          else
            BillingSectionLayout(
              searchController: _searchController,
              filterMode: _billingFilter,
              onSearchChanged: (_) => _loadBookings(),
              onFilterModeSelected: (BillingFilterMode mode) {
                setState(() {
                  _billingFilter = mode;
                });
                _loadBookings();
              },
            ),
          const SizedBox(height: AppSpacing.s16),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_errorMessage != null)
            AppInfoPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    _errorMessage!,
                    style: AppTypography.bodyText.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  AppPrimaryButton(
                    label: 'Retry',
                    icon: Icons.refresh_rounded,
                    onPressed: _loadBookings,
                  ),
                ],
              ),
            )
          else
            ServiceHistoryListLayout(
              bookings: _bookings,
              emptyTitle: _showHistoryTab
                  ? 'No completed services yet'
                  : 'No matching billing records',
              emptySubtitle: _showHistoryTab
                  ? 'Completed services automatically appear here.'
                  : 'Create a booking or switch the billing filter.',
              onSelectBooking: _openBookingDetails,
              onMarkPaid: canModifyBilling ? _markPaid : null,
              onMarkCompleted:
                  (!_showHistoryTab && canUpdateStatus) ? _markCompleted : null,
            ),
        ],
      ),
    );
  }
}
