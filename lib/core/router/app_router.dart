import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Đường dẫn của các màn hình, gom một chỗ để tránh gõ nhầm chuỗi.
abstract final class AppRoutes {
  static const products = '/';
  static const cart = '/cart';
  static const checkout = '/cart/checkout';
  static const login = '/login';

  static String productDetail(int id) => '/products/$id';
}

/// Tạo router của app. Dùng hàm để mỗi test có một router riêng.
GoRouter createAppRouter({String initialLocation = AppRoutes.products}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.products,
        builder: (context, state) => const _PlaceholderScreen('Sản phẩm'),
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
            builder: (context, state) => const _PlaceholderScreen('Giỏ hàng'),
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
        builder: (context, state) => const _PlaceholderScreen('Đăng nhập'),
      ),
    ],
    errorBuilder: (context, state) =>
        const _PlaceholderScreen('Không tìm thấy trang'),
  );
}

/// Màn hình tạm. Thay bằng màn hình thật trong `features/` rồi xóa class này.
class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(child: Text('Đang phát triển')),
    );
  }
}
