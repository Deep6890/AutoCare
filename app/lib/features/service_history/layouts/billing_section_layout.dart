import 'package:flutter/material.dart';

import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';

/// Filter mode for the Billing & Pending Services section.
enum BillingFilterMode {
  pending('Pending Services'),
  unpaid('Unpaid Bills'),
  paid('Paid Bills'),
  all('All');

  const BillingFilterMode(this.label);

  final String label;
}

/// Filter layout for searching and filtering active/unpaid/paid billing records.
class BillingSectionLayout extends StatelessWidget {
  const BillingSectionLayout({
    super.key,
    required this.searchController,
    required this.filterMode,
    required this.onSearchChanged,
    required this.onFilterModeSelected,
  });

  final TextEditingController searchController;
  final BillingFilterMode filterMode;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<BillingFilterMode> onFilterModeSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppSearchField(
          controller: searchController,
          hintText: 'Search billing by vehicle registration...',
          onChanged: onSearchChanged,
        ),
        const SizedBox(height: AppSpacing.s12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              for (int i = 0; i < BillingFilterMode.values.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: AppSpacing.s8),
                AppCategoryChip(
                  label: BillingFilterMode.values[i].label,
                  selected: filterMode == BillingFilterMode.values[i],
                  onTap: () =>
                      onFilterModeSelected(BillingFilterMode.values[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
