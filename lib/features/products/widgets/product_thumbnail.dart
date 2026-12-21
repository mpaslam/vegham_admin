import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/image_url_helper.dart';

class ProductThumbnail extends StatelessWidget {
  final String? imageUrl;
  final String category;
  final double size;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;
  final VoidCallback? onTap;

  const ProductThumbnail({
    super.key,
    this.imageUrl,
    required this.category,
    this.size = 42,
    this.width,
    this.height,
    this.borderRadius = 10,
    this.fit = BoxFit.cover,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = ImageUrlHelper.resolve(imageUrl);
    final (icon, color) = _categoryStyle(category);
    final effectiveWidth = width ?? size;
    final effectiveHeight = height ?? size;
    final iconSize =
        (effectiveWidth < effectiveHeight ? effectiveWidth : effectiveHeight) *
        0.5;

    final placeholder = Container(
      width: effectiveWidth,
      height: effectiveHeight,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Icon(icon, color: color, size: iconSize.clamp(18.0, 48.0)),
    );

    Widget content;
    if (resolvedUrl == null) {
      content = placeholder;
    } else {
      content = Container(
        width: effectiveWidth,
        height: effectiveHeight,
        decoration: BoxDecoration(
          color: AppColors.tableHeader,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.network(
          resolvedUrl,
          width: effectiveWidth,
          height: effectiveHeight,
          fit: fit,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                      : null,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: color.withValues(alpha: 0.12),
              alignment: Alignment.center,
              child: Icon(
                Icons.broken_image_outlined,
                color: color,
                size: iconSize.clamp(18.0, 48.0),
              ),
            );
          },
        ),
      );
    }

    if (onTap == null) {
      return content;
    }

    return Tooltip(
      message: 'Preview image',
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: content,
        ),
      ),
    );
  }

  (IconData, Color) _categoryStyle(String category) {
    switch (category.toLowerCase()) {
      case 'vegetables':
        return (Icons.eco_outlined, AppColors.approved);
      case 'fruits':
        return (Icons.apple_outlined, AppColors.rejected);
      case 'dairy':
        return (Icons.water_drop_outlined, AppColors.infoBlue);
      case 'bakery':
        return (Icons.bakery_dining_outlined, AppColors.pending);
      case 'beverages':
        return (Icons.local_drink_outlined, AppColors.purple);
      case 'snacks':
        return (Icons.cookie_outlined, AppColors.pending);
      case 'household':
        return (Icons.cleaning_services_outlined, AppColors.infoBlue);
      case 'grocery':
      default:
        return (Icons.shopping_basket_outlined, AppColors.darkGreen);
    }
  }
}
