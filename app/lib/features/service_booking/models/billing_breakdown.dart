/// Computed billing breakdown for a service booking in INR.
class BillingBreakdown {
  const BillingBreakdown({
    required this.serviceCharges,
    required this.sparePartsCharges,
    required this.subtotal,
    required this.discountAmount,
    required this.amountAfterDiscount,
    required this.gstAmount,
    required this.totalAmount,
  });

  final double serviceCharges;
  final double sparePartsCharges;
  final double subtotal;
  final double discountAmount;
  final double amountAfterDiscount;
  final double gstAmount;
  final double totalAmount;
}
