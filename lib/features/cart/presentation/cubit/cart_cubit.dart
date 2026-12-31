import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../products/presentation/widgets/product_card.dart';
import '../../data/models/cart_item.dart';
import 'cart_state.dart';

/// Quản lý trạng thái giỏ hàng bằng Cubit (`flutter_bloc`).
class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  void addProduct(DemoProduct product) {
    final items = List<CartItem>.from(state.items);
    final index = items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      items[index] = items[index].copyWith(
        quantity: items[index].quantity + 1,
      );
    } else {
      items.add(CartItem(product: product, quantity: 1));
    }
    emit(CartState(items: List.unmodifiable(items)));
  }

  void incrementQuantity(int productId) {
    final items = List<CartItem>.from(state.items);
    final index = items.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;

    items[index] = items[index].copyWith(
      quantity: items[index].quantity + 1,
    );
    emit(CartState(items: List.unmodifiable(items)));
  }

  void decrementQuantity(int productId) {
    final items = List<CartItem>.from(state.items);
    final index = items.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;

    final current = items[index];
    if (current.quantity <= 1) {
      items.removeAt(index);
    } else {
      items[index] = current.copyWith(quantity: current.quantity - 1);
    }
    emit(CartState(items: List.unmodifiable(items)));
  }

  void removeProduct(int productId) {
    final items = state.items
        .where((item) => item.product.id != productId)
        .toList(growable: false);
    emit(CartState(items: List.unmodifiable(items)));
  }

  void clear() {
    if (state.isEmpty) return;
    emit(const CartState());
  }
}
