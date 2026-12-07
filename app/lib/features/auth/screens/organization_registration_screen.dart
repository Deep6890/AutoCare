import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../services/auth_service.dart';

/// Initial setup screen shown once on first launch to register the service
/// centre organization and its Founder account.
class OrganizationRegistrationScreen extends StatefulWidget {
  const OrganizationRegistrationScreen({
    super.key,
    required this.authService,
    required this.onRegistered,
  });

  final AuthService authService;
  final Future<void> Function(String serviceCentreName, String ownerName)
      onRegistered;

  @override
  State<OrganizationRegistrationScreen> createState() =>
      _OrganizationRegistrationScreenState();
}

class _OrganizationRegistrationScreenState
    extends State<OrganizationRegistrationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _centreController = TextEditingController();
  final TextEditingController _ownerController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isSubmitting = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _centreController.dispose();
    _ownerController.dispose();
    _contactController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await widget.authService.registerOrganization(
        serviceCentreName: _centreController.text,
        ownerName: _ownerController.text,
        contactNumber: _contactController.text,
        username: _usernameController.text,
        password: _passwordController.text,
      );
      await widget.onRegistered(
        _centreController.text.trim(),
        _ownerController.text.trim(),
      );
    } on ArgumentError catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.message?.toString() ?? 'Invalid details.';
        });
      }
    } on StateError catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.message;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.s24,
          ),
          children: <Widget>[
            Text.rich(
              TextSpan(
                text: 'Auto',
                style: AppTypography.mainScreenHeading.copyWith(
                  color: colors.onSurface,
                ),
                children: <InlineSpan>[
                  TextSpan(
                    text: 'Care',
                    style: AppTypography.mainScreenHeading.copyWith(
                      color: AppColors.accentText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              'Register your service centre organization and Founder account to get started.',
              style: AppTypography.bodyText.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.s24),
            AppInfoPanel(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Organization Setup',
                      style: AppTypography.sectionHeading.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    TextFormField(
                      controller: _centreController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Service Centre Name',
                        hintText: 'e.g. Deep AutoCare',
                        prefixIcon: Icon(Icons.store_outlined),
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
                      controller: _ownerController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Owner / Founder Name',
                        hintText: 'e.g. Deep',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Owner/founder name is required';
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
                        prefixIcon: Icon(Icons.phone_outlined),
                        counterText: '',
                      ),
                      validator: (String? value) {
                        if (!RegExp(r'^\d{10}$').hasMatch(value?.trim() ?? '')) {
                          return 'Contact number must be exactly 10 digits';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.controlGap),
                    TextFormField(
                      controller: _usernameController,
                      decoration: const InputDecoration(
                        labelText: 'Founder Username',
                        hintText: 'Minimum 3 characters',
                        prefixIcon: Icon(Icons.alternate_email_rounded),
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
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        hintText: 'Minimum 4 characters',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (String? value) {
                        if ((value?.length ?? 0) < 4) {
                          return 'Password must be at least 4 characters';
                        }
                        return null;
                      },
                    ),
                    if (_errorMessage != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.s12),
                      Text(
                        _errorMessage!,
                        style: AppTypography.bodyText.copyWith(
                          color: colors.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.s20),
                    AppPrimaryButton(
                      label: _isSubmitting
                          ? 'Creating Organization...'
                          : 'Register Organization',
                      icon: Icons.verified_user_outlined,
                      onPressed: _isSubmitting ? null : _submit,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
