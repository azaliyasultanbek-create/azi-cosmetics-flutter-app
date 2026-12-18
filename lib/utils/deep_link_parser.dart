/// Extracts the product id from a deep link / route name.
///
/// Supported inputs (all resolve to id 5):
///  * `narxoz://store/product/5`  (iOS passes the full URL)
///  * `/product/5`                (Android passes only the path)
///  * `/store/product/5`
class DeepLinkParser {
  const DeepLinkParser._();

  static int? productId(String? routeName) {
    if (routeName == null || routeName.isEmpty) return null;
    final uri = Uri.tryParse(routeName);
    if (uri == null) return null;

    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    final index = segments.indexOf('product');
    if (index == -1 || index + 1 >= segments.length) return null;
    return int.tryParse(segments[index + 1]);
  }
}
