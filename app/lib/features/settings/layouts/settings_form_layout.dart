import 'package:flutter/material.dart';

import 'package:app/features/vehicles/models/vehicle_type.dart';
import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../models/app_settings.dart';
import '../models/app_theme_option.dart';
import '../widgets/theme_option_tile.dart';

/// Form layout managing all four SharedPreferences-backed application settings.
class SettingsFormLayout extends StatelessWidget {
  const SettingsFormLayout({
    super.key,
    required this.formKey,
    required this.centreNameController,
    required this.adminNameController,
    required this.selectedTheme,
    required this.lastVehicleTypeFilter,
    required this.onThemeSelected,
    required this.onVehicleFilterSelected,
    required this.onSaveProfile,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController centreNameController;
  final TextEditingController adminNameController;
  final AppThemeOption selectedTheme;
  final String lastVehicleTypeFilter;
  final ValueChanged<AppThemeOption> onThemeSelected;
  final ValueChanged<String> onVehicleFilterSelected;
  final VoidCallback onSaveProfile;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final List<String> filterOptions = <String>[
      AppSettings.allVehicleTypesFilter,
      VehicleType.twoWheeler.label,
      VehicleType.fourWheeler.label,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppInfoPanel(
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.store_outlined,
                      size: AppDimensions.iconSize,
                      color: colors.onSurface,
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Text(
                      'Service Centre Profile',
                      style: AppTypography.sectionHeading.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                TextFormField(
                  controller: centreNameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Service Centre Name',
                    hintText: 'Enter service centre name',
                    prefixIcon: Icon(Icons.business_outlined),
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Service centre name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.controlGap),
                TextFormField(
                  controller: adminNameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => onSaveProfile(),
                  decoration: const InputDecoration(
                    labelText: 'Administrator Name',
                    hintText: 'Enter administrator name',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Administrator name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.s16),
                AppPrimaryButton(
                  label: 'Save Profile',
                  icon: Icons.save_outlined,
                  onPressed: onSaveProfile,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        AppInfoPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    Icons.palette_outlined,
                    size: AppDimensions.iconSize,
                    color: colors.onSurface,
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Text(
                    'Preferred Application Theme',
                    style: AppTypography.sectionHeading.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(
                'Applied immediately and restored on restart.',
                style: AppTypography.metadata.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: <Widget>[
                  for (final AppThemeOption option in AppThemeOption.values)
                    ThemeOptionTile(
                      option: option,
                      selected: selectedTheme == option,
                      onTap: () => onThemeSelected(option),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        AppInfoPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    Icons.filter_alt_outlined,
                    size: AppDimensions.iconSize,
                    color: colors.onSurface,
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Text(
                    'Default Vehicle-Type Filter',
                    style: AppTypography.sectionHeading.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(
                'Synced automatically with Vehicle Management.',
                style: AppTypography.metadata.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: <Widget>[
                  for (final String option in filterOptions)
                    AppCategoryChip(
                      label: option,
                      selected: lastVehicleTypeFilter == option,
                      onTap: () => onVehicleFilterSelected(option),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
