import 'product.dart';

/// One line of the shopping cart.
///
/// Immutable on purpose: [CartProvider] replaces the whole object via
/// [copyWith], so every change is a *new* value and `notifyListeners()` always
/// tells widgets about a real change.
class CartItem {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  double get subtotal => product.price * quantity;

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        product: Product.fromJson(json['product'] as Map<String, dynamic>),
        quantity: (json['quantity'] as num).toInt(),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'product': product.toJson(),
        'quantity': quantity,
      };
}
