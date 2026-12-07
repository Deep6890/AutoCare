import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../models/fuel_type.dart';
import '../models/vehicle.dart';
import '../models/vehicle_type.dart';

/// Modal bottom sheet form for registering or updating a customer vehicle.
class VehicleFormSheet extends StatefulWidget {
  const VehicleFormSheet({
    super.key,
    this.initialVehicle,
    required this.onSave,
  });

  final Vehicle? initialVehicle;
  final Future<void> Function({
    required String customerName,
    required String contactNumber,
    required String registrationNumber,
    required String brand,
    required String model,
    required VehicleType vehicleType,
    required FuelType fuelType,
  }) onSave;

  @override
  State<VehicleFormSheet> createState() => _VehicleFormSheetState();
}

class _VehicleFormSheetState extends State<VehicleFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _customerNameController;
  late final TextEditingController _contactController;
  late final TextEditingController _registrationController;
  late final TextEditingController _brandController;
  late final TextEditingController _modelController;

  late VehicleType _vehicleType;
  late FuelType _fuelType;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final Vehicle? v = widget.initialVehicle;
    _customerNameController = TextEditingController(text: v?.customerName ?? '');
    _contactController = TextEditingController(text: v?.contactNumber ?? '');
    _registrationController =
        TextEditingController(text: v?.registrationNumber ?? '');
    _brandController = TextEditingController(text: v?.brand ?? '');
    _modelController = TextEditingController(text: v?.model ?? '');
    _vehicleType = v?.vehicleType ?? VehicleType.twoWheeler;
    _fuelType = v?.fuelType ?? FuelType.petrol;
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _contactController.dispose();
    _registrationController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await widget.onSave(
        customerName: _customerNameController.text,
        contactNumber: _contactController.text,
        registrationNumber: _registrationController.text,
        brand: _brandController.text,
        model: _modelController.text,
        vehicleType: _vehicleType,
        fuelType: _fuelType,
      );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on ArgumentError catch (e) {
      setState(() {
        _errorMessage = e.message?.toString() ?? 'Invalid vehicle details.';
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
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
    final bool isEditing = widget.initialVehicle != null;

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
                isEditing ? 'Update Vehicle' : 'Register Vehicle',
                style: AppTypography.cardHeading.copyWith(
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              TextFormField(
                controller: _customerNameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Customer Name',
                  hintText: 'Enter customer full name',
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Customer name is required';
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
                  final String trimmed = value?.trim() ?? '';
                  if (!RegExp(r'^\d{10}$').hasMatch(trimmed)) {
                    return 'Contact number must be exactly 10 digits';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.controlGap),
              TextFormField(
                controller: _registrationController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Vehicle Registration Number',
                  hintText: 'e.g. GJ01AB1234',
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Registration number is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.controlGap),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: _brandController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Brand',
                        hintText: 'e.g. Honda',
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Brand is required';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.controlGap),
                  Expanded(
                    child: TextFormField(
                      controller: _modelController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Model',
                        hintText: 'e.g. City',
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Model is required';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s16),
              Text(
                'Vehicle Type',
                style: AppTypography.buttonLabel.copyWith(
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    for (int i = 0; i < VehicleType.values.length; i++) ...<Widget>[
                      if (i > 0) const SizedBox(width: AppSpacing.s8),
                      AppCategoryChip(
                        label: VehicleType.values[i].label,
                        selected: _vehicleType == VehicleType.values[i],
                        onTap: () {
                          setState(() {
                            _vehicleType = VehicleType.values[i];
                          });
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              Text(
                'Fuel Type',
                style: AppTypography.buttonLabel.copyWith(
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    for (int i = 0; i < FuelType.values.length; i++) ...<Widget>[
                      if (i > 0) const SizedBox(width: AppSpacing.s8),
                      AppCategoryChip(
                        label: FuelType.values[i].label,
                        selected: _fuelType == FuelType.values[i],
                        onTap: () {
                          setState(() {
                            _fuelType = FuelType.values[i];
                          });
                        },
                      ),
                    ],
                  ],
                ),
              ),
              if (_errorMessage != null) ...<Widget>[
                const SizedBox(height: AppSpacing.s12),
                Text(
                  _errorMessage!,
                  style: AppTypography.bodyText.copyWith(color: colors.error),
                ),
              ],
              const SizedBox(height: AppSpacing.s20),
              AppPrimaryButton(
                label: _isSaving
                    ? 'Saving...'
                    : (isEditing ? 'Update Vehicle' : 'Add Vehicle'),
                icon: isEditing ? Icons.save_outlined : Icons.add_rounded,
                onPressed: _isSaving ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
