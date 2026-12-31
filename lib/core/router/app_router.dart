import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/cart/presentation/cubit/cart_cubit.dart';
import '../../features/cart/presentation/screens/cart_screen.dart';
import '../../features/products/presentation/screens/products_screen.dart';

/// Đường dẫn của các màn hình, gom một chỗ để tránh gõ nhầm chuỗi.
abstract final class AppRoutes {
  static const products = '/';
  static const cart = '/cart';
  static const checkout = '/cart/checkout';
  static const login = '/login';

  static String productDetail(int id) => '/products/$id';
}

/// Tạo router của app. Dùng hàm để mỗi test có một router riêng.
GoRouter createAppRouter({
  String initialLocation = AppRoutes.products,
  CartCubit? cartCubit,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          if (cartCubit != null) {
            return BlocProvider.value(value: cartCubit, child: child);
          }
          return BlocProvider(
            create: (_) => CartCubit(),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: AppRoutes.products,
            builder: (context, state) => const ProductsScreen(),
            routes: [
              // Route con: mở chi tiết thì nút back quay về danh sách.
              GoRoute(
                path: 'products/:id',
                builder: (context, state) {
                  final id = int.tryParse(state.pathParameters['id']!);
                  if (id == null) {
                    return const _PlaceholderScreen('Không tìm thấy sản phẩm');
                  }
                  return _PlaceholderScreen('Chi tiết sản phẩm $id');
                },
              ),
              GoRoute(
                path: 'cart',
                builder: (context, state) => const CartScreen(),
                routes: [
                  GoRoute(
                    path: 'checkout',
                    builder: (context, state) =>
                        const _PlaceholderScreen('Đặt hàng'),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.login,
            builder: (context, state) => _PlaceholderScreen(
              'Đăng nhập',
              buttons: [
                OutlinedButton(
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(AppRoutes.products);
                    }
                  },
                  child: const Text('Quay lại'),
                ),
              ],
            ),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) =>
        const _PlaceholderScreen('Không tìm thấy trang'),
  );
}

/// Màn hình tạm. Thay bằng màn hình thật trong `features/` rồi xóa class này.
class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen(this.title, {this.buttons = const []});

  final String title;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Đang phát triển'),
            if (buttons.isNotEmpty) ...[
              const SizedBox(height: 16),
              ...buttons,
            ],
          ],
        ),
      ),
    );
  }
}
