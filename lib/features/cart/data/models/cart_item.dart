import '../../../products/presentation/widgets/product_card.dart';

/// Một dòng sản phẩm trong giỏ hàng (sản phẩm + số lượng).
class CartItem {
  const CartItem({
    required this.product,
    required this.quantity,
  }) : assert(quantity > 0, 'Số lượng trong giỏ phải lớn hơn 0');

  final DemoProduct product;
  final int quantity;

  int get subtotal => product.price * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      quantity: quantity ?? this.quantity,
    );
  }
}
