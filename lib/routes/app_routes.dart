class AppRoutes {
  static const String home = '/';
  static const String cart = '/cart';
  static const String favorites = '/favorites';
  static const String settings = '/settings';

  static String product(int id) {
    return '/product/$id';
  }
}
