import '../constants/api_constants.dart';

/// Resolves backend image paths into absolute HTTP/HTTPS URLs.
class ImageUrlHelper {
  ImageUrlHelper._();

  /// Converts [imagePath] into an absolute URL using [ApiConstants.baseUrl].
  ///
  /// Returns `null` if [imagePath] is `null` or empty/whitespace.
  /// Preserves absolute HTTP/HTTPS URLs and avoids duplicating `/api`.
  static String? resolve(String? imagePath) {
    if (imagePath == null) return null;
    final trimmed = imagePath.trim();
    if (trimmed.isEmpty) return null;

    final lower = trimmed.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return trimmed;
    }

    final baseUri = Uri.parse(ApiConstants.baseUrl);
    final origin = '${baseUri.scheme}://${baseUri.authority}';
    final basePath = baseUri.path.endsWith('/')
        ? baseUri.path.substring(0, baseUri.path.length - 1)
        : baseUri.path;

    final normalizedPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';

    if (basePath.isNotEmpty &&
        (normalizedPath == basePath ||
            normalizedPath.startsWith('$basePath/'))) {
      return '$origin$normalizedPath';
    }

    return '$origin$basePath$normalizedPath';
  }
}
