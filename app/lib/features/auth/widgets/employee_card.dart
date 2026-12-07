import 'package:flutter/material.dart';

import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../models/app_user.dart';

/// Atomic card displaying an employee's account summary and permission controls.
class EmployeeCard extends StatelessWidget {
  const EmployeeCard({
    super.key,
    required this.employee,
    required this.onEditAccess,
  });

  final AppUser employee;
  final VoidCallback onEditAccess;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return AppInfoPanel(
      onTap: onEditAccess,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  employee.name,
                  style: AppTypography.sectionHeading.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
              AppStatusBadge(
                label: employee.role.label,
                accent: true,
              ),
              const SizedBox(width: AppSpacing.s8),
              AppStatusBadge(
                label: employee.isActive ? 'Active' : 'Disabled',
                emphasized: employee.isActive,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            '@${employee.username}  •  ${employee.contactNumber}',
            style: AppTypography.metadata.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onEditAccess,
              icon: const Icon(
                Icons.admin_panel_settings_outlined,
                size: AppDimensions.iconSize,
              ),
              label: const Text('Permissions'),
            ),
          ),
        ],
      ),
    );
  }
}
