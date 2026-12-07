import 'package:app/features/vehicles/models/vehicle_type.dart';

import '../models/billing_breakdown.dart';
import '../models/service_item_option.dart';

/// Sequential billing calculator implementing the exact AutoCare formula.
abstract final class BillingCalculator {
  static const double discountThreshold = 3000.0;
  static const double discountRate = 0.10;
  static const double gstRate = 0.18;

  /// Calculates the sequential billing breakdown for [selectedServices] and
  /// [sparePartsCharges] according to [vehicleType].
  static BillingBreakdown calculate({
    required VehicleType vehicleType,
    required List<ServiceItemOption> selectedServices,
    required double sparePartsCharges,
  }) {
    final double serviceCharges = selectedServices.fold<double>(
      0.0,
      (double sum, ServiceItemOption option) =>
          sum + option.priceFor(vehicleType),
    );
    final double safeSpareParts = sparePartsCharges < 0 ? 0.0 : sparePartsCharges;
    final double subtotal = _roundCurrency(serviceCharges + safeSpareParts);
    final double discount = subtotal >= discountThreshold
        ? _roundCurrency(subtotal * discountRate)
        : 0.0;
    final double amountAfterDiscount = _roundCurrency(subtotal - discount);
    final double gst = _roundCurrency(amountAfterDiscount * gstRate);
    final double total = _roundCurrency(amountAfterDiscount + gst);

    return BillingBreakdown(
      serviceCharges: _roundCurrency(serviceCharges),
      sparePartsCharges: _roundCurrency(safeSpareParts),
      subtotal: subtotal,
      discountAmount: discount,
      amountAfterDiscount: amountAfterDiscount,
      gstAmount: gst,
      totalAmount: total,
    );
  }

  static double _roundCurrency(double value) {
    return (value * 100).roundToDouble() / 100.0;
  }
}
