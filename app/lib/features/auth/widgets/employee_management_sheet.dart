import 'package:flutter/material.dart';

import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../models/app_user.dart';
import '../models/user_permissions.dart';
import '../models/user_role.dart';
import '../services/auth_service.dart';
import 'employee_card.dart';
import 'employee_form_sheet.dart';

/// Founder modal sheet for listing, adding, and configuring organization employees.
class EmployeeManagementSheet extends StatefulWidget {
  const EmployeeManagementSheet({
    super.key,
    required this.authService,
  });

  final AuthService authService;

  @override
  State<EmployeeManagementSheet> createState() =>
      _EmployeeManagementSheetState();
}

class _EmployeeManagementSheetState extends State<EmployeeManagementSheet> {
  List<AppUser> _employees = const <AppUser>[];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final List<AppUser> list =
          await widget.authService.getOrganizationEmployees();
      if (mounted) {
        setState(() {
          _employees = list;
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

  Future<void> _openForm({AppUser? employee}) async {
    final bool? saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (BuildContext context) {
        return EmployeeFormSheet(
          existingEmployee: employee,
          onCreate: ({
            required String name,
            required String contactNumber,
            required String username,
            required String password,
            required UserRole role,
            required UserPermissions permissions,
          }) async {
            await widget.authService.registerEmployee(
              name: name,
              contactNumber: contactNumber,
              username: username,
              password: password,
              role: role,
              customPermissions: permissions,
            );
          },
          onUpdateAccess: ({
            required AppUser employee,
            required UserRole role,
            required UserPermissions permissions,
            required bool isActive,
          }) {
            return widget.authService.updateEmployeeAccess(
              employee: employee,
              role: role,
              permissions: permissions,
              isActive: isActive,
            );
          },
        );
      },
    );

    if (saved == true) {
      await _loadEmployees();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.screenHorizontal,
        right: AppSpacing.screenHorizontal,
        top: AppSpacing.s20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.s24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Organization Employees',
                  style: AppTypography.cardHeading.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
              AppCircleIconButton(
                icon: Icons.person_add_outlined,
                tooltip: 'Add employee',
                isActive: true,
                onPressed: () => _openForm(),
              ),
              const SizedBox(width: AppSpacing.s8),
              AppCircleIconButton(
                icon: Icons.close_rounded,
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_employees.isEmpty)
            AppInfoPanel(
              child: Text(
                'No employees registered yet. Tap + to add an employee account.',
                style: AppTypography.bodyText.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 420),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _employees.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.controlGap),
                itemBuilder: (BuildContext context, int index) {
                  final AppUser emp = _employees[index];
                  return EmployeeCard(
                    employee: emp,
                    onEditAccess: () => _openForm(employee: emp),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
