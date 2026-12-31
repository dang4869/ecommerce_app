import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../cart/presentation/cubit/cart_state.dart';
import '../widgets/product_card.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  static const _categories = [
    'Tất cả',
    'Điện tử',
    'Thời trang',
    'Giày dép',
    'Phụ kiện',
    'Gia dụng',
  ];

  static const _demoProducts = [
    DemoProduct(
      id: 1,
      name: 'Tai nghe Bluetooth Chống Ồn Pro',
      category: 'Điện tử',
      price: 1490000,
      rating: 4.9,
      icon: Icons.headphones_rounded,
      tintColor: Colors.deepPurple,
      discountPercent: 20,
    ),
    DemoProduct(
      id: 2,
      name: 'Giày Chạy Bộ Ultra Light',
      category: 'Giày dép',
      price: 1250000,
      rating: 4.8,
      icon: Icons.directions_run_rounded,
      tintColor: Colors.teal,
      discountPercent: 15,
    ),
    DemoProduct(
      id: 3,
      name: 'Áo Khoác Bomber Minimal',
      category: 'Thời trang',
      price: 680000,
      rating: 4.7,
      icon: Icons.checkroom_rounded,
      tintColor: Colors.indigo,
    ),
    DemoProduct(
      id: 4,
      name: 'Đồng Hồ Thông Minh Fit S2',
      category: 'Phụ kiện',
      price: 2190000,
      rating: 4.9,
      icon: Icons.watch_rounded,
      tintColor: Colors.orange,
      discountPercent: 25,
    ),
    DemoProduct(
      id: 5,
      name: 'Bình Giữ Nhiệt Inox 750ml',
      category: 'Gia dụng',
      price: 320000,
      rating: 4.6,
      icon: Icons.local_cafe_rounded,
      tintColor: Colors.brown,
    ),
    DemoProduct(
      id: 6,
      name: 'Balo Laptop Chống Nước 15.6"',
      category: 'Phụ kiện',
      price: 590000,
      rating: 4.8,
      icon: Icons.backpack_rounded,
      tintColor: Colors.blueGrey,
      discountPercent: 10,
    ),
  ];

  final _searchController = TextEditingController();
  final _favoriteIds = <int>{1, 4};

  String _selectedCategory = 'Tất cả';
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<DemoProduct> get _filteredProducts {
    final query = _searchQuery.trim().toLowerCase();
    return _demoProducts.where((product) {
      final matchesCategory =
          _selectedCategory == 'Tất cả' ||
          product.category == _selectedCategory;
      final matchesQuery =
          query.isEmpty || product.name.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void _toggleFavorite(int id) {
    setState(() {
      if (_favoriteIds.contains(id)) {
        _favoriteIds.remove(id);
      } else {
        _favoriteIds.add(id);
      }
    });
  }

  void _addToCart(DemoProduct product) {
    context.read<CartCubit>().addProduct(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Đã thêm "${product.name}" vào giỏ hàng'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          action: SnackBarAction(
            label: 'Xem giỏ',
            onPressed: () => context.go(AppRoutes.cart),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final products = _filteredProducts;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              titleSpacing: 16,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Xin chào,',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    'Khám phá hôm nay',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              actions: [
                BlocSelector<CartCubit, CartState, int>(
                  selector: (state) => state.totalQuantity,
                  builder: (context, count) {
                    return IconButton(
                      tooltip: 'Giỏ hàng',
                      onPressed: () => context.go(AppRoutes.cart),
                      icon: Badge.count(
                        count: count,
                        isLabelVisible: count > 0,
                        child: const Icon(Icons.shopping_bag_outlined),
                      ),
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: IconButton(
                    tooltip: 'Đăng nhập',
                    onPressed: () => context.push(AppRoutes.login),
                    icon: const Icon(Icons.person_outline_rounded),
                  ),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SearchBar(
                      controller: _searchController,
                      query: _searchQuery,
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                      onClear: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    ),
                    const SizedBox(height: 16),
                    _PromoBanner(
                      onPressed: () =>
                          setState(() => _selectedCategory = 'Tất cả'),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Danh mục',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 42,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final selected = category == _selectedCategory;
                    return ChoiceChip(
                      label: Text(category),
                      selected: selected,
                      onSelected: (_) {
                        setState(() => _selectedCategory = category);
                      },
                    );
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Sản phẩm nổi bật',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${products.length} sản phẩm',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (products.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 48,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Không tìm thấy sản phẩm phù hợp',
                          style: theme.textTheme.titleSmall,
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final product = products[index];
                    return ProductCard(
                      product: product,
                      isFavorite: _favoriteIds.contains(product.id),
                      onTap: () =>
                          context.go(AppRoutes.productDetail(product.id)),
                      onToggleFavorite: () => _toggleFavorite(product.id),
                      onAddToCart: () => _addToCart(product),
                    );
                  }, childCount: products.length),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Tìm kiếm sản phẩm...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: query.isEmpty
            ? null
            : IconButton(
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded),
              ),
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [colorScheme.primary, colorScheme.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.onPrimary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'ƯU ĐÃI CUỐI TUẦN',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Giảm đến 40%\nBộ sưu tập mới',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.tonal(
                  onPressed: onPressed,
                  child: const Text('Khám phá ngay'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            Icons.local_mall_rounded,
            size: 72,
            color: colorScheme.onPrimary.withValues(alpha: 0.85),
          ),
        ],
      ),
    );
  }
}
