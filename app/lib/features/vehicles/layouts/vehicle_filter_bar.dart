import 'package:flutter/material.dart';

import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../models/vehicle_type.dart';

/// Layout combining vehicle search input and horizontal vehicle-type filter chips.
class VehicleFilterBar extends StatelessWidget {
  const VehicleFilterBar({
    super.key,
    required this.searchController,
    required this.selectedType,
    required this.onSearchChanged,
    required this.onTypeSelected,
  });

  final TextEditingController searchController;
  final VehicleType? selectedType;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<VehicleType?> onTypeSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppSearchField(
          controller: searchController,
          hintText: 'Search by customer name or registration...',
          onChanged: onSearchChanged,
        ),
        const SizedBox(height: AppSpacing.s12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              AppCategoryChip(
                label: 'All',
                selected: selectedType == null,
                onTap: () => onTypeSelected(null),
              ),
              const SizedBox(width: AppSpacing.s8),
              AppCategoryChip(
                label: VehicleType.twoWheeler.label,
                selected: selectedType == VehicleType.twoWheeler,
                onTap: () => onTypeSelected(VehicleType.twoWheeler),
              ),
              const SizedBox(width: AppSpacing.s8),
              AppCategoryChip(
                label: VehicleType.fourWheeler.label,
                selected: selectedType == VehicleType.fourWheeler,
                onTap: () => onTypeSelected(VehicleType.fourWheeler),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
