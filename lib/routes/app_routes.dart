/// Route names. Kept free of screen imports so widgets can use them without
/// creating circular dependencies with the router.
class AppRoutes {
  const AppRoutes._();

  static const String home = '/';
  static const String cart = '/cart';
  static const String favorites = '/favorites';
  static const String settings = '/settings';

  /// `/product/12` - also what the deep link `narxoz://store/product/12`
  /// is resolved to.
  static String product(int id) => '/product/$id';
}
