import '../../data/models/cart_item.dart';

/// Trạng thái bất biến (immutable) của giỏ hàng.
class CartState {
  const CartState({this.items = const []});

  final List<CartItem> items;

  bool get isEmpty => items.isEmpty;

  int get totalQuantity =>
      items.fold(0, (sum, item) => sum + item.quantity);

  int get totalPrice =>
      items.fold(0, (sum, item) => sum + item.subtotal);
}
