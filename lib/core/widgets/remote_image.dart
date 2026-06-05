import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/url_helper.dart';

/// Network image that resolves relative API paths and shows graceful
/// placeholder / error states.
class RemoteImage extends StatelessWidget {
  const RemoteImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.image_rounded,
  });

  final String? path;
  final BoxFit fit;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final url = resolveImageUrl(path);
    if (url == null) return _placeholder();

    return Image.network(
      url,
      fit: fit,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(color: AppColors.slate100);
      },
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }

  Widget _placeholder() => Container(
        color: AppColors.slate100,
        alignment: Alignment.center,
        child: Icon(fallbackIcon, color: AppColors.slate300, size: 28),
      );
}
