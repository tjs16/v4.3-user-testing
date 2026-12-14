import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/images.dart';

class CustomImage extends StatelessWidget {
  final String image;
  final double? height;
  final double? width;
  final BoxFit? fit;
  final bool isNotification;
  final String placeholder;
  final bool isHovered;
  final Color? color;
  final int? cacheWidth;
  final int? cacheHeight;
  const CustomImage({super.key,
    required this.image, this.height, this.width, this.fit = BoxFit.cover, this.isNotification = false,
    this.placeholder = '', this.isHovered = false, this.color, this.cacheWidth, this.cacheHeight,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasAxisHint = cacheWidth != null || cacheHeight != null;
    // Explicit cache hints and explicit width/height keep the exact old decode maths.
    // A missing axis passes null (not 100) so Flutter scales it proportionally.
    if (hasAxisHint || width != null || height != null) {
      final int? decodeWidth = hasAxisHint ? cacheWidth : ImageCacheHelper.pixels(context, width);
      final int? decodeHeight = hasAxisHint ? cacheHeight : ImageCacheHelper.pixels(context, height);
      return _image(context, decodeWidth, decodeHeight);
    }
    // No explicit size and no cache hint: decode at the real box size instead of a
    // fixed 100 logical px that stretches blurry in full-width heroes. When a
    // constraint is unbounded (infinite), ImageCacheHelper.pixels returns null,
    // so the image decodes at full resolution - .round() never sees infinity.
    return LayoutBuilder(builder: (BuildContext context, BoxConstraints constraints) {
      final int? decodeWidth = ImageCacheHelper.pixels(context, constraints.maxWidth);
      // Single axis unless fill: passing both width and height triggers
      // ResizeImagePolicy.exact, which pre-stretches the bitmap to the box
      // ratio before BoxFit.cover/contain paints. Width-only lets the decoder
      // derive height from the source and keep its aspect ratio.
      final int? decodeHeight = fit == BoxFit.fill ? ImageCacheHelper.pixels(context, constraints.maxHeight) : null;
      return _image(context, decodeWidth, decodeHeight);
    });
  }

  Widget _image(BuildContext context, int? decodeWidth, int? decodeHeight) {
    return AnimatedScale(
      scale: isHovered ? 1.1 : 1.0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: CachedNetworkImage(
        color: color,
        imageUrl: kIsWeb ? '${AppConstants.baseUrl}/image-proxy?url=$image' : image, height: height, width: width, fit: fit,
        memCacheWidth: decodeWidth, memCacheHeight: decodeHeight,
        placeholder: (context, url) => Image.asset(
          placeholder.isNotEmpty ? placeholder : (isNotification ? Images.notificationPlaceholder : Images.placeholder),
          height: height, width: width, fit: BoxFit.cover, color: color,
          cacheWidth: decodeWidth, cacheHeight: decodeHeight,
        ),
        fadeInDuration: const Duration(milliseconds: 150),
        fadeOutDuration: const Duration(milliseconds: 100),
        errorWidget: (context, url, error) => Image.asset(
          placeholder.isNotEmpty ? placeholder : (isNotification ? Images.notificationPlaceholder : Images.placeholder),
          height: height, width: width, fit: BoxFit.cover, color: color,
          cacheWidth: decodeWidth, cacheHeight: decodeHeight,
        ),
      ),
    );
  }
}
