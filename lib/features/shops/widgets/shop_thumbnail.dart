import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/image_url_helper.dart';

class ShopThumbnail extends StatelessWidget {
  final String? imageUrl;
  final String shopName;
  final double size;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;
  final VoidCallback? onTap;

  const ShopThumbnail({
    super.key,
    this.imageUrl,
    this.shopName = '',
    this.size = 44,
    this.width,
    this.height,
    this.borderRadius = 10,
    this.fit = BoxFit.cover,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = ImageUrlHelper.resolve(imageUrl);
    final effectiveWidth = width ?? size;
    final effectiveHeight = height ?? size;
    final iconSize =
        (effectiveWidth < effectiveHeight ? effectiveWidth : effectiveHeight) *
        0.48;

    final placeholder = Container(
      width: effectiveWidth,
      height: effectiveHeight,
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AppColors.borderBright),
      ),
      child: Icon(
        Icons.storefront_rounded,
        color: AppColors.neonGreen,
        size: iconSize.clamp(18.0, 52.0),
      ),
    );

    Widget content;
    if (resolvedUrl == null) {
      content = placeholder;
    } else {
      content = Container(
        width: effectiveWidth,
        height: effectiveHeight,
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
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
                  color: AppColors.neonGreen,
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
              color: AppColors.surfaceElevated,
              alignment: Alignment.center,
              child: Icon(
                Icons.storefront_outlined,
                color: AppColors.secondaryText,
                size: iconSize.clamp(18.0, 52.0),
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
      message: resolvedUrl != null ? 'Preview shop image' : shopName,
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
}
