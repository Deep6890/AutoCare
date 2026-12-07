import 'package:flutter/material.dart';

import 'package:app/core/utils/currency_formatter.dart';
import 'package:app/features/vehicles/models/vehicle_type.dart';
import 'package:app/theme/theme.dart';
import '../models/service_item_option.dart';

/// Selectable service option tile showing the vehicle-type-specific price.
class ServiceCheckboxTile extends StatelessWidget {
  const ServiceCheckboxTile({
    super.key,
    required this.option,
    required this.vehicleType,
    required this.selected,
    required this.onChanged,
  });

  final ServiceItemOption option;
  final VehicleType vehicleType;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final double price = option.priceFor(vehicleType);

    return CheckboxListTile(
      value: selected,
      onChanged: (bool? value) => onChanged(value ?? false),
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(
        option.name,
        style: AppTypography.bodyText.copyWith(
          color: colors.onSurface,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      secondary: Text(
        CurrencyFormatter.formatInr(price),
        style: AppTypography.buttonLabel.copyWith(
          color: colors.onSurface,
        ),
      ),
    );
  }
}
