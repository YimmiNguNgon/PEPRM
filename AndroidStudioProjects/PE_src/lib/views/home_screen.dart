// ==============================================================================
// File này dùng để làm gì?
//   👉 Màn hình "Trang chủ" – hiển thị nút dẫn vào Danh Sách Sản Phẩm.
//      Khi người dùng chọn sản phẩm từ danh sách, HomeScreen gọi callback
//      để MainScreen chuyển sang tab Product Detail (BottomNav luôn hiện).
// Nó thuộc layer nào trong MVVM?
//   👉 Thuộc lớp View (V).
// ==============================================================================

import 'package:flutter/material.dart';
import '../models/product.dart';
import 'product_list_screen.dart';

class HomeScreen extends StatelessWidget {
  // Callback do MainScreen truyền xuống.
  // Khi người dùng chọn sản phẩm trong ProductListScreen,
  // callback này được gọi để chuyển sang tab Product Detail.
  final void Function(Product product) onGoToProductDetail;

  const HomeScreen({super.key, required this.onGoToProductDetail});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.store, size: 80, color: Colors.blue),
              const SizedBox(height: 16),
              const Text(
                'Product Manager',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Quản lý danh sách sản phẩm',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 40),

              // ── Nút dẫn vào ProductListScreen ──
              // Tại sao vẫn dùng Navigator.push() ở đây?
              // 👉 ProductListScreen là màn hình phụ (quản lý CRUD) không nằm trong 3 tab chính.
              //    Nó được push lên trên MainScreen nhưng truyền callback `onSelectProduct`
              //    để khi chọn sản phẩm → quay lại MainScreen (pop) và đổi sang tab Product Detail.
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductListScreen(
                          // Khi người dùng tap vào 1 sản phẩm từ danh sách:
                          // 1. Pop màn ProductListScreen
                          // 2. MainScreen._goToTab(1, product: p) → chuyển sang tab Product Detail
                          onSelectProduct: (p) {
                            Navigator.pop(context); // Quay về MainScreen
                            onGoToProductDetail(p); // Đổi sang tab Product Detail
                          },
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.list),
                  label: const Text('Danh sách sản phẩm',
                      style: TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
