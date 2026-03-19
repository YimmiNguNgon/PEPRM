// ==============================================================================
// File này dùng để làm gì?
//   👉 Màn hình gốc chứa thanh điều hướng BottomNavigationBar (3 tab: Home | Product Detail | Cart).
//      BottomNav luôn hiển thị ở TẤT CẢ các màn hình (không bị mất khi navigate).
// Nó thuộc layer nào trong MVVM?
//   👉 Thuộc View (V) – Layer hiển thị Giao Diện và xử lý sự kiện điều hướng.
// ==============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product.dart';
import 'home_screen.dart';
import 'product_detail_screen.dart';
import 'cart_screen.dart';
import '../viewmodels/cart_viewmodel.dart';

// ==============================================================================
// Provider lưu sản phẩm đang được chọn để hiển thị ở tab Product Detail.
// Tại sao dùng StateProvider<Product?>?
// 👉 Cho phép HomeScreen/ProductListScreen set sản phẩm được chọn,
//    và ProductDetailScreen đọc sản phẩm đó – không cần truyền qua constructor.
// ==============================================================================
final selectedProductProvider = StateProvider<Product?>((ref) => null);

// Tại sao dùng ConsumerStatefulWidget?
// 👉 Cần quản lý `_selectedIndex` (state nội bộ) ĐỒng thời đọc cartProvider
//    để hiển thị badge số lượng trên tab Cart.
class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  // Biến giữ số thứ tự Tab đang được chọn
  // 0: Home | 1: Product Detail | 2: Cart
  int _selectedIndex = 0;

  // ==============================================================================
  // Hàm điều hướng tab – được truyền xuống HomeScreen/ProductListScreen
  // để các màn con có thể đổi tab mà không dùng Navigator.push().
  // Tại sao không dùng Navigator.push()?
  // 👉 Navigator.push() tạo Route mới phủ lên, che khuất BottomNavigationBar.
  //    Gọi _goToTab() chỉ đổi index trong IndexedStack → BottomNav luôn hiện.
  // ==============================================================================
  void _goToTab(int index, {Product? product}) {
    if (product != null) {
      // Gán sản phẩm được chọn vào provider trước khi đổi tab
      ref.read(selectedProductProvider.notifier).state = product;
    }
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    // Watch cartProvider để badge số lượng trên tab Cart tự cập nhật
    // khi người dùng thêm/xóa sản phẩm
    final cartVm = ref.watch(cartProvider.notifier);
    final itemCount = ref.watch(cartProvider.select(
      // Tại sao dùng .select()?
      // 👉 Chỉ rebuild MainScreen khi itemCount thay đổi, không phải mọi lúc
      //    cartProvider thay đổi → tối ưu hiệu suất.
      (_) => cartVm.itemCount,
    ));

    return Scaffold(
      // Tại sao dùng IndexedStack?
      // 👉 Duy trì trạng thái của các trang ẩn thay vì phá hủy & build lại mỗi lần đổi tab.
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          // Index 0 – Home: truyền callback để điều hướng tab từ HomeScreen
          HomeScreen(onGoToProductDetail: (p) => _goToTab(1, product: p)),

          // Index 1 – Product Detail: đọc sản phẩm từ selectedProductProvider
          _ProductDetailTabWrapper(
            // Callback khi nhấn nút "Back" trên ProductDetailScreen:
            // 1. Xóa sản phẩm đang xem (về placeholder)
            // 2. Chuyển về tab Home (index 0)
            onBack: () {
              ref.read(selectedProductProvider.notifier).state = null;
              setState(() => _selectedIndex = 0);
            },
          ),

          // Index 2 – Cart
          // Truyền callback để CartScreen có thể điều hướng về tab Home hoặc Product Detail.
          // Tại sao không dùng Navigator.pop() trong CartScreen?
          // 👉 CartScreen là 1 tab trong IndexedStack (không phải route push),
          //    nên dùng _goToTab() để đổi tab mà không mất BottomNavigationBar.
          CartScreen(
            onGoToHome: () => setState(() => _selectedIndex = 0),
            onGoToProductDetail: () => setState(() => _selectedIndex = 1),
          ),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed, // Cần type.fixed khi có ≥ 3 tab
        items: [
          // Tab 0 – Home
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),

          // Tab 1 – Product Detail
          const BottomNavigationBarItem(
            icon: Icon(Icons.phone_iphone_outlined),
            activeIcon: Icon(Icons.phone_iphone),
            label: 'Product Detail',
          ),

          // Tab 2 – Cart với badge số lượng
          // Tại sao dùng Stack + Badge?
          // 👉 Flutter không có thuộc tính badge sẵn trong BottomNavigationBarItem.
          //    Chúng ta tự dựng badge bằng Stack để hiển thị số lượng sản phẩm.
          BottomNavigationBarItem(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.shopping_cart_outlined),
                if (itemCount > 0)
                  Positioned(
                    right: -6,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '$itemCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            activeIcon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.shopping_cart),
                if (itemCount > 0)
                  Positioned(
                    right: -6,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '$itemCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            label: 'Cart',
          ),
        ],
      ),
    );
  }
}

// ==============================================================================
// Wrapper cho tab Product Detail – đọc selectedProductProvider và truyền vào
// ProductDetailScreen. Tách ra widget riêng để tránh rebuild toàn bộ MainScreen.
// ==============================================================================
class _ProductDetailTabWrapper extends ConsumerWidget {
  // Callback khi người dùng nhấn nút Back trên ProductDetailScreen
  final VoidCallback onBack;

  const _ProductDetailTabWrapper({required this.onBack});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(selectedProductProvider);
    // product == null → hiện placeholder "Chọn sản phẩm để xem chi tiết"
    // product != null → hiện full detail với nút Back
    return ProductDetailScreen(product: product, onBack: onBack);
  }
}
