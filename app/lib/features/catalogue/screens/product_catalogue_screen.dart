import 'package:flutter/material.dart';

import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../layouts/catalogue_list_layout.dart';
import '../models/catalogue_product.dart';
import '../services/catalogue_service.dart';

/// Main Screen 5: Online Spare Parts Catalogue powered by DummyJSON REST API.
class ProductCatalogueScreen extends StatefulWidget {
  const ProductCatalogueScreen({
    super.key,
    required this.catalogueService,
  });

  final CatalogueService catalogueService;

  @override
  State<ProductCatalogueScreen> createState() => _ProductCatalogueScreenState();
}

class _ProductCatalogueScreenState extends State<ProductCatalogueScreen> {
  List<CatalogueProduct> _products = const <CatalogueProduct>[];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final List<CatalogueProduct> items =
          await widget.catalogueService.getProducts();
      if (mounted) {
        setState(() {
          _products = items;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: _fetchProducts,
      child: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
          vertical: AppSpacing.s16,
        ),
        children: <Widget>[
          AppScreenHeader(
            title: 'Product Catalogue',
            subtitle: 'Reference spare parts from online API',
            actions: <Widget>[
              AppCircleIconButton(
                icon: Icons.refresh_rounded,
                tooltip: 'Refresh catalogue',
                onPressed: _isLoading ? null : _fetchProducts,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          AppInfoPanel(
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.info_outline_rounded,
                  size: AppDimensions.iconSize,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Text(
                    'Demonstration catalogue only. Enter confirmed spare parts charges separately in ₹ INR on the Service Booking screen.',
                    style: AppTypography.metadata.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          CatalogueListLayout(
            isLoading: _isLoading,
            errorMessage: _errorMessage,
            products: _products,
            onRetry: _fetchProducts,
          ),
        ],
      ),
    );
  }
}
