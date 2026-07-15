import 'package:flutter/cupertino.dart';
import '../../core/theme/avatar_colors.dart';

class NetworkCityImage extends StatelessWidget {
  const NetworkCityImage({
    super.key,
    required this.url,
    this.fallbackAsset,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String url;
  final String? fallbackAsset;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final imageUrl = url.trim();
    if (imageUrl.startsWith('assets/images/cities/')) {
      return _assetOrPlaceholder(imageUrl);
    }
    return _assetOrPlaceholder(fallbackAsset);
  }

  Widget _assetOrPlaceholder(String? asset) {
    if (asset != null && asset.startsWith('assets/images/cities/')) {
      return Image.asset(
        asset,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) =>
            _CityImagePlaceholder(width: width, height: height),
      );
    }
    return _CityImagePlaceholder(width: width, height: height);
  }
}

class _CityImagePlaceholder extends StatelessWidget {
  const _CityImagePlaceholder({this.width, this.height});

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: AvatarColors.darkSurface.withValues(alpha: 0.5),
      child: Icon(
        CupertinoIcons.photo_fill,
        color: AvatarColors.sand.withValues(alpha: 0.6),
      ),
    );
  }
}
