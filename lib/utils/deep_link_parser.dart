class DeepLinkParser {
  static int? productId(String? routeName) {
    if (routeName == null || routeName.isEmpty) return null;

    final uri = Uri.tryParse(routeName);
    if (uri == null) return null;

    final parts = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    final index = parts.indexOf('product');
    if (index == -1 || index + 1 >= parts.length) return null;

    return int.tryParse(parts[index + 1]);
  }
}
