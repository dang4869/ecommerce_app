import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ecommerce_app/core/router/app_router.dart';

void main() {
  Future<GoRouter> pumpRouter(WidgetTester tester, String location) async {
    final router = createAppRouter(initialLocation: location);
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    return router;
  }

  final screens = {
    AppRoutes.products: 'Sản phẩm',
    AppRoutes.productDetail(5): 'Chi tiết sản phẩm 5',
    '/products/abc': 'Không tìm thấy sản phẩm',
    AppRoutes.cart: 'Giỏ hàng',
    AppRoutes.checkout: 'Đặt hàng',
    AppRoutes.login: 'Đăng nhập',
    '/khong-ton-tai': 'Không tìm thấy trang',
  };

  screens.forEach((location, title) {
    testWidgets('$location hiện "$title"', (tester) async {
      await pumpRouter(tester, location);

      expect(find.text(title), findsOneWidget);
    });
  });

  testWidgets('back từ chi tiết sản phẩm quay về danh sách', (tester) async {
    await pumpRouter(tester, AppRoutes.productDetail(5));

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Sản phẩm'), findsOneWidget);
  });
}
