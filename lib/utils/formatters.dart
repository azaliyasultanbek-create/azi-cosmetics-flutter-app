String formatPrice(double value) {
  return '\$${value.toStringAsFixed(2)}';
}

String prettyCategory(String slug) {
  if (slug.isEmpty) return slug;
  final text = slug.replaceAll('-', ' ');
  return text[0].toUpperCase() + text.substring(1);
}
