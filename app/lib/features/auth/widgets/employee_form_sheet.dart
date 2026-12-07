import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../models/app_user.dart';
import '../models/user_permissions.dart';
import '../models/user_role.dart';

/// Modal form sheet for Founder to add an employee or configure permissions.
class EmployeeFormSheet extends StatefulWidget {
  const EmployeeFormSheet({
    super.key,
    this.existingEmployee,
    required this.onCreate,
    required this.onUpdateAccess,
  });

  final AppUser? existingEmployee;
  final Future<void> Function({
    required String name,
    required String contactNumber,
    required String username,
    required String password,
    required UserRole role,
    required UserPermissions permissions,
  }) onCreate;
  final Future<void> Function({
    required AppUser employee,
    required UserRole role,
    required UserPermissions permissions,
    required bool isActive,
  }) onUpdateAccess;

  @override
  State<EmployeeFormSheet> createState() => _EmployeeFormSheetState();
}

class _EmployeeFormSheetState extends State<EmployeeFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  late UserRole _role;
  late UserPermissions _permissions;
  bool _isActive = true;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final AppUser? existing = widget.existingEmployee;
    if (existing != null) {
      _role = existing.role;
      _permissions = existing.permissions;
      _isActive = existing.isActive;
    } else {
      _role = UserRole.mechanic;
      _permissions = UserPermissions.forRole(_role);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final AppUser? existing = widget.existingEmployee;
    if (existing == null && !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      if (existing == null) {
        await widget.onCreate(
          name: _nameController.text,
          contactNumber: _contactController.text,
          username: _usernameController.text,
          password: _passwordController.text,
          role: _role,
          permissions: _permissions,
        );
      } else {
        await widget.onUpdateAccess(
          employee: existing,
          role: _role,
          permissions: _permissions,
          isActive: _isActive,
        );
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on ArgumentError catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.message?.toString() ?? 'Invalid input.';
        });
      }
    } on StateError catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.message;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isEditing = widget.existingEmployee != null;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.screenHorizontal,
        right: AppSpacing.screenHorizontal,
        top: AppSpacing.s20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.s24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                isEditing
                    ? 'Configure ${widget.existingEmployee!.name}'
                    : 'Add Employee Account',
                style: AppTypography.cardHeading.copyWith(
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              if (!isEditing) ...<Widget>[
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Employee Name',
                    hintText: 'e.g. Rahul',
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Employee name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.controlGap),
                TextFormField(
                  controller: _contactController,
                  keyboardType: TextInputType.number,
                  maxLength: 10,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Contact Number',
                    hintText: '10-digit mobile number',
                    counterText: '',
                  ),
                  validator: (String? value) {
                    if (!RegExp(r'^\d{10}$').hasMatch(value?.trim() ?? '')) {
                      return 'Contact number must be 10 digits';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.controlGap),
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    hintText: 'Unique login identifier',
                  ),
                  validator: (String? value) {
                    if ((value?.trim().length ?? 0) < 3) {
                      return 'Username must be at least 3 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.controlGap),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    hintText: 'Minimum 4 characters',
                  ),
                  validator: (String? value) {
                    if ((value?.length ?? 0) < 4) {
                      return 'Password must be at least 4 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.s16),
              ],
              Text(
                'Role',
                style: AppTypography.buttonLabel.copyWith(
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: <Widget>[
                  for (final UserRole role in UserRole.employeeRoles)
                    AppCategoryChip(
                      label: role.label,
                      selected: _role == role,
                      onTap: () {
                        setState(() {
                          _role = role;
                          if (!isEditing) {
                            _permissions = UserPermissions.forRole(role);
                          }
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s16),
              Text(
                'Permissions',
                style: AppTypography.buttonLabel.copyWith(
                  color: colors.onSurface,
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Manage Vehicles'),
                value: _permissions.canManageVehicles,
                onChanged: (bool value) {
                  setState(() {
                    _permissions =
                        _permissions.copyWith(canManageVehicles: value);
                  });
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Create Service Bookings'),
                value: _permissions.canCreateBookings,
                onChanged: (bool value) {
                  setState(() {
                    _permissions =
                        _permissions.copyWith(canCreateBookings: value);
                  });
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Update & Complete Services'),
                value: _permissions.canUpdateServiceStatus,
                onChanged: (bool value) {
                  setState(() {
                    _permissions =
                        _permissions.copyWith(canUpdateServiceStatus: value);
                  });
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Modify Billing & Mark Paid'),
                value: _permissions.canModifyBilling,
                onChanged: (bool value) {
                  setState(() {
                    _permissions =
                        _permissions.copyWith(canModifyBilling: value);
                  });
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Delete Vehicles / History Records'),
                value: _permissions.canDeleteRecords,
                onChanged: (bool value) {
                  setState(() {
                    _permissions =
                        _permissions.copyWith(canDeleteRecords: value);
                  });
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('View Organization Activity Logs'),
                value: _permissions.canViewActivityLogs,
                onChanged: (bool value) {
                  setState(() {
                    _permissions =
                        _permissions.copyWith(canViewActivityLogs: value);
                  });
                },
              ),
              if (isEditing)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Account Active'),
                  value: _isActive,
                  onChanged: (bool value) {
                    setState(() {
                      _isActive = value;
                    });
                  },
                ),
              if (_errorMessage != null) ...<Widget>[
                const SizedBox(height: AppSpacing.s8),
                Text(
                  _errorMessage!,
                  style: AppTypography.bodyText.copyWith(color: colors.error),
                ),
              ],
              const SizedBox(height: AppSpacing.s16),
              AppPrimaryButton(
                label: _isSaving
                    ? 'Saving...'
                    : (isEditing ? 'Save Permissions' : 'Create Employee'),
                icon: isEditing ? Icons.save_outlined : Icons.person_add_outlined,
                onPressed: _isSaving ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
