import 'package:flutter/material.dart';

import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../models/catalogue_product.dart';

/// Atomic product card displaying vehicle catalogue details with safe image handling.
class CatalogueProductCard extends StatelessWidget {
  const CatalogueProductCard({
    super.key,
    required this.product,
  });

  final CatalogueProduct product;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return AppInfoPanel(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _ProductThumbnail(imageUrl: product.imageUrl),
          const SizedBox(width: AppSpacing.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  product.title,
                  style: AppTypography.sectionHeading.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  product.description,
                  style: AppTypography.bodyText.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.s12),
                Row(
                  children: <Widget>[
                    AppStatusBadge(
                      label: '\$${product.price.toStringAsFixed(2)}',
                      accent: true,
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Icon(
                      Icons.star_outline_rounded,
                      size: AppDimensions.iconSize,
                      color: colors.onSurface,
                    ),
                    const SizedBox(width: AppSpacing.s4),
                    Text(
                      product.rating.toStringAsFixed(1),
                      style: AppTypography.buttonLabel.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductThumbnail extends StatelessWidget {
  const _ProductThumbnail({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    const double size = 84.0;

    final Widget placeholder = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: AppRadius.panel,
      ),
      child: Icon(
        Icons.build_circle_outlined,
        size: AppSpacing.s32,
        color: colors.onSurfaceVariant,
      ),
    );

    final String? url = imageUrl;
    if (url == null || url.isEmpty) {
      return placeholder;
    }

    return ClipRRect(
      borderRadius: AppRadius.panel,
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        loadingBuilder: (
          BuildContext context,
          Widget child,
          ImageChunkEvent? progress,
        ) {
          if (progress == null) {
            return child;
          }
          return SizedBox(
            width: size,
            height: size,
            child: const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (_, _, _) => placeholder,
      ),
    );
  }
}
