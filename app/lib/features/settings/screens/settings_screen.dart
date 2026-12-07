import 'package:flutter/material.dart';

import 'package:app/features/activity/services/activity_service.dart';
import 'package:app/features/activity/widgets/activity_log_sheet.dart';
import 'package:app/features/auth/models/app_user.dart';
import 'package:app/features/auth/models/organization.dart';
import 'package:app/features/auth/services/auth_service.dart';
import 'package:app/features/auth/widgets/employee_management_sheet.dart';
import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../layouts/settings_form_layout.dart';
import '../models/app_settings.dart';
import '../models/app_theme_option.dart';
import '../services/settings_service.dart';

/// Main Screen 6: Application Preferences, Account Session, Employees & Logs.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.settingsService,
    required this.authService,
    required this.activityService,
    required this.organization,
    required this.currentUser,
  });

  final SettingsService settingsService;
  final AuthService authService;
  final ActivityService activityService;
  final Organization organization;
  final AppUser currentUser;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _centreController;
  late final TextEditingController _adminController;
  late AppSettings _lastSyncedSettings;

  @override
  void initState() {
    super.initState();
    _lastSyncedSettings = widget.settingsService.settings;
    _centreController =
        TextEditingController(text: _lastSyncedSettings.serviceCentreName);
    _adminController =
        TextEditingController(text: _lastSyncedSettings.administratorName);
  }

  @override
  void didUpdateWidget(covariant SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final AppSettings current = widget.settingsService.settings;
    if (current.serviceCentreName != _lastSyncedSettings.serviceCentreName) {
      _centreController.text = current.serviceCentreName;
    }
    if (current.administratorName != _lastSyncedSettings.administratorName) {
      _adminController.text = current.administratorName;
    }
    _lastSyncedSettings = current;
  }

  @override
  void dispose() {
    _centreController.dispose();
    _adminController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await widget.settingsService.updateProfile(
      serviceCentreName: _centreController.text,
      administratorName: _adminController.text,
    );
    if (widget.currentUser.isFounder) {
      await widget.authService.updateOrganizationName(_centreController.text);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preferences saved.')),
      );
    }
  }

  Future<void> _openEmployeeManagement() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (BuildContext context) {
        return EmployeeManagementSheet(authService: widget.authService);
      },
    );
  }

  Future<void> _openActivityLogs() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (BuildContext context) {
        return ActivityLogSheet(
          activityService: widget.activityService,
          currentUser: widget.currentUser,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppSettings settings = widget.settingsService.settings;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool canViewLogs =
        widget.currentUser.isFounder ||
        widget.currentUser.permissions.canViewActivityLogs;

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.s16,
      ),
      children: <Widget>[
        AppScreenHeader(
          title: 'Settings',
          subtitle: 'Preferences persist across app restarts',
          actions: <Widget>[
            AppCircleIconButton(
              icon: Icons.logout_rounded,
              tooltip: 'Logout',
              onPressed: () => widget.authService.logout(),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s16),
        AppFeatureCard(
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      widget.organization.name,
                      style: AppTypography.cardHeading.copyWith(
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      '${widget.currentUser.name} (${widget.currentUser.role.label})  •  @${widget.currentUser.username}',
                      style: AppTypography.bodyText.copyWith(
                        color: AppColors.primaryText.withValues(alpha: 0.78),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      'Org ID: ${widget.organization.id}',
                      style: AppTypography.metadata.copyWith(
                        color: AppColors.primaryText.withValues(alpha: 0.72),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s8,
                      children: <Widget>[
                        AppStatusBadge(
                          label: settings.themeOption.label,
                          emphasized: true,
                        ),
                        AppStatusBadge(
                          label: 'Filter: ${settings.lastVehicleTypeFilter}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              const Icon(
                Icons.verified_user_outlined,
                size: AppSpacing.s32,
                color: AppColors.primaryText,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        AppInfoPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Organization & Session',
                style: AppTypography.sectionHeading.copyWith(
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              if (widget.currentUser.isFounder) ...<Widget>[
                AppPrimaryButton(
                  label: 'Manage Employees & Permissions',
                  icon: Icons.group_outlined,
                  onPressed: _openEmployeeManagement,
                ),
                const SizedBox(height: AppSpacing.controlGap),
              ],
              if (canViewLogs) ...<Widget>[
                AppPrimaryButton(
                  label: 'View Organization Activity Logs',
                  icon: Icons.history_edu_outlined,
                  isSecondary: true,
                  onPressed: _openActivityLogs,
                ),
                const SizedBox(height: AppSpacing.controlGap),
              ],
              AppPrimaryButton(
                label: 'Logout (${widget.currentUser.name})',
                icon: Icons.logout_rounded,
                isSecondary: true,
                onPressed: () => widget.authService.logout(),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        SettingsFormLayout(
          formKey: _formKey,
          centreNameController: _centreController,
          adminNameController: _adminController,
          selectedTheme: settings.themeOption,
          lastVehicleTypeFilter: settings.lastVehicleTypeFilter,
          onThemeSelected: (AppThemeOption option) {
            widget.settingsService.updateTheme(option);
          },
          onVehicleFilterSelected: (String filter) {
            widget.settingsService.updateLastVehicleTypeFilter(filter);
          },
          onSaveProfile: _saveProfile,
        ),
      ],
    );
  }
}
