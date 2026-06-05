import '../config/app_config.dart';

/// Resolves a (possibly relative) image path returned by the API into an
/// absolute URL the app can render.
String? resolveImageUrl(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('http')) return path;
  final clean = path.startsWith('/') ? path.substring(1) : path;
  return '${AppConfig.assetBaseUrl}/$clean';
}
