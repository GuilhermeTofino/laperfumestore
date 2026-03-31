import 'perfume.dart';

class CartItem {
  final String id;
  final Perfume perfume;
  final int quantity;

  const CartItem({
    required this.id,
    required this.perfume,
    this.quantity = 1,
  });

  CartItem copyWith({
    String? id,
    Perfume? perfume,
    int? quantity,
  }) {
    return CartItem(
      id: id ?? this.id,
      perfume: perfume ?? this.perfume,
      quantity: quantity ?? this.quantity,
    );
  }
}
