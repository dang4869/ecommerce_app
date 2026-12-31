import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ecommerce_app/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:ecommerce_app/features/cart/presentation/screens/cart_screen.dart';
import 'package:ecommerce_app/features/products/presentation/widgets/product_card.dart';

void main() {
  const sampleProduct = DemoProduct(
    id: 1,
    name: 'Tai nghe Test',
    category: 'Điện tử',
    price: 500000,
    rating: 4.8,
    icon: Icons.headphones_rounded,
    tintColor: Colors.deepPurple,
  );

  group('CartCubit', () {
    test('thêm cùng sản phẩm sẽ gộp số lượng và tính đúng tổng tiền', () {
      final cubit = CartCubit();
      addTearDown(cubit.close);

      cubit.addProduct(sampleProduct);
      cubit.addProduct(sampleProduct);

      expect(cubit.state.items.length, 1);
      expect(cubit.state.totalQuantity, 2);
      expect(cubit.state.totalPrice, 1000000);
    });

    test('giảm số lượng từ 1 xuống 0 sẽ xóa sản phẩm khỏi giỏ', () {
      final cubit = CartCubit();
      addTearDown(cubit.close);

      cubit.addProduct(sampleProduct);
      cubit.decrementQuantity(sampleProduct.id);

      expect(cubit.state.isEmpty, isTrue);
      expect(cubit.state.totalPrice, 0);
    });
  });

  group('CartScreen', () {
    testWidgets('hiện trạng thái trống khi chưa có sản phẩm', (tester) async {
      final cubit = CartCubit();
      addTearDown(cubit.close);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: const CartScreen(),
          ),
        ),
      );

      expect(find.text('Giỏ hàng của bạn đang trống'), findsOneWidget);
      expect(find.text('Tiếp tục mua sắm'), findsOneWidget);
    });

    testWidgets('hiện sản phẩm và cập nhật tổng tiền khi bấm tăng số lượng', (
      tester,
    ) async {
      final cubit = CartCubit()..addProduct(sampleProduct);
      addTearDown(cubit.close);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: const CartScreen(),
          ),
        ),
      );

      expect(find.text('Tai nghe Test'), findsOneWidget);
      expect(find.text('500.000đ'), findsWidgets);

      await tester.tap(find.byTooltip('Tăng số lượng'));
      await tester.pump();

      expect(cubit.state.totalQuantity, 2);
      expect(find.text('1.000.000đ'), findsWidgets);
    });
  });
}
