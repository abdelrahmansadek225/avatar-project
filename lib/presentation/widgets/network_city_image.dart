import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import '../../core/theme/avatar_colors.dart';

class NetworkCityImage extends StatelessWidget {
  const NetworkCityImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final imageUrl = url.trim();
    if (imageUrl.isEmpty) {
      return _CityImagePlaceholder(width: width, height: height);
    }

    if (imageUrl.startsWith('assets/')) {
      return Image.asset(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) =>
            _CityImagePlaceholder(width: width, height: height),
      );
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      fadeInDuration: const Duration(milliseconds: 160),
      placeholder: (context, url) => Container(
        width: width,
        height: height,
        color: AvatarColors.darkSurface.withValues(alpha: 0.5),
        child: const CupertinoActivityIndicator(),
      ),
      errorWidget: (context, url, error) =>
          _CityImagePlaceholder(width: width, height: height),
    );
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
