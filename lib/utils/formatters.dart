/// `19.5` -> `$19.50`
String formatPrice(double value) => '\$${value.toStringAsFixed(2)}';

/// `skin-care` -> `Skin care`
String prettyCategory(String slug) {
  if (slug.isEmpty) return slug;
  final text = slug.replaceAll('-', ' ');
  return text[0].toUpperCase() + text.substring(1);
}
