import 'package:flutter/material.dart';

import 'package:app/core/utils/currency_formatter.dart';
import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../models/billing_breakdown.dart';

/// Atomic billing breakdown panel showing sequential charges, discount, GST, and total.
class BillingSummaryCard extends StatelessWidget {
  const BillingSummaryCard({
    super.key,
    required this.billing,
  });

  final BillingBreakdown billing;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return AppFeatureCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Billing Summary',
            style: AppTypography.sectionHeading.copyWith(
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          _row('Service Charges', billing.serviceCharges),
          const SizedBox(height: AppSpacing.s8),
          _row('Spare Parts Charges', billing.sparePartsCharges),
          const SizedBox(height: AppSpacing.s8),
          _row('Subtotal', billing.subtotal, bold: true),
          const SizedBox(height: AppSpacing.s8),
          _row(
            billing.discountAmount > 0 ? 'Discount (10%)' : 'Discount (below ₹3,000)',
            -billing.discountAmount,
          ),
          const SizedBox(height: AppSpacing.s8),
          _row('Amount After Discount', billing.amountAfterDiscount),
          const SizedBox(height: AppSpacing.s8),
          _row('GST (18%)', billing.gstAmount),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
            child: Divider(
              color: AppColors.primaryText.withValues(alpha: 0.2),
              height: 1,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Final Payable Amount',
                style: AppTypography.sectionHeading.copyWith(
                  color: AppColors.primaryText,
                ),
              ),
              Text(
                CurrencyFormatter.formatInr(billing.totalAmount),
                style: AppTypography.cardHeading.copyWith(
                  color: colors.primary == AppColors.primaryText
                      ? AppColors.primaryText
                      : AppColors.primaryText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(String label, double amount, {bool bold = false}) {
    final TextStyle style = (bold ? AppTypography.buttonLabel : AppTypography.bodyText)
        .copyWith(color: AppColors.primaryText);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Flexible(child: Text(label, style: style)),
        Text(CurrencyFormatter.formatInr(amount), style: style),
      ],
    );
  }
}
