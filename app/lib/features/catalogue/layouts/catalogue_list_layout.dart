import 'package:flutter/material.dart';

import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../models/catalogue_product.dart';
import '../widgets/catalogue_product_card.dart';

/// Layout handling loading, error, empty, and loaded states for the product catalogue.
class CatalogueListLayout extends StatelessWidget {
  const CatalogueListLayout({
    super.key,
    required this.isLoading,
    required this.errorMessage,
    required this.products,
    required this.onRetry,
  });

  final bool isLoading;
  final String? errorMessage;
  final List<CatalogueProduct> products;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.s40),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (errorMessage != null) {
      return AppInfoPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Icon(
              Icons.wifi_off_rounded,
              size: AppSpacing.s32,
              color: colors.error,
            ),
            const SizedBox(height: AppSpacing.s12),
            Text(
              'Unable to load spare parts catalogue',
              textAlign: TextAlign.center,
              style: AppTypography.sectionHeading.copyWith(
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: AppTypography.metadata.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            AppPrimaryButton(
              label: 'Retry',
              icon: Icons.refresh_rounded,
              onPressed: onRetry,
            ),
          ],
        ),
      );
    }

    if (products.isEmpty) {
      return AppInfoPanel(
        child: Column(
          children: <Widget>[
            Icon(
              Icons.storefront_outlined,
              size: AppSpacing.s32,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              'No products returned',
              style: AppTypography.sectionHeading.copyWith(
                color: colors.onSurface,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.controlGap),
      itemBuilder: (BuildContext context, int index) {
        return CatalogueProductCard(product: products[index]);
      },
    );
  }
}
