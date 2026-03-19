// ==============================================================================
// File này dùng để làm gì?
//   👉 Màn hình Chi Tiết Sản Phẩm: hiển thị ảnh, tên, rating, giá cũ/mới,
//      mô tả ngắn và nút "Add to Cart".
// Nó thuộc layer nào trong MVVM?
//   👉 Thuộc lớp View (V) - Biểu diễn dữ liệu cho người dùng.
// ==============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product.dart';
import '../models/cart_item.dart';
import '../viewmodels/cart_viewmodel.dart';


// Tại sao dùng ConsumerStatelessWidget?
// 👉 Màn hình cần đọc cartProvider để thực hiện "Add to Cart",
//    nhưng không cần quản lý state nội bộ nên StatelessWidget là đủ.
class ProductDetailScreen extends ConsumerWidget {

  // Khi product == null: hiển thị dạng Tab Placeholder (BottomNav).
  // Khi product != null: hiển thị chi tiết sản phẩm đầy đủ.
  final Product? product;

  // Callback khi nhấn nút Back – chỉ dùng khi product != null.
  // Xóa selectedProduct và quay về tab Home (do MainScreen xử lý).
  final VoidCallback? onBack;

  const ProductDetailScreen({super.key, this.product, this.onBack});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Product Detail',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
        // Hiển thị nút Back chỉ khi đang xem chi tiết sản phẩm (product != null).
        // Tại sao không dùng Navigator.pop()?
        // Đây là Tab trong IndexedStack, không phải push route → không có route để pop.
        // onBack() do MainScreen cung cấp: xóa selectedProduct + đổi về tab Home.
        leading: product != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Quay lại',
                onPressed: onBack,
              )
            : null,
        automaticallyImplyLeading: false,
      ),

      // ── BODY: Placeholder hoặc nội dung đầy đủ ──
      // Tại sao bỏ bottomNavigationBar để đặt nút "Add to Cart"?
      // Đặt bán ở bottomNavigationBar sẽ cạnh tranh với BottomNav của MainScreen
      // gây hiện tượng 2 thanh đáy chồng nhau. Thay vào đó, đặt button ở cuối body.
      body: product == null
          ? _buildPlaceholder()
          : Column(
              children: [
                Expanded(child: _buildDetail(context, ref, product!)),
                _buildAddToCartBar(context, ref, product!),
              ],
            ),
    );
  }

  // ==============================================================================
  // Placeholder hiển thị khi người dùng nhấn Tab "Product Detail" trên BottomNav
  // mà chưa chọn sản phẩm nào từ danh sách.
  // ==============================================================================
  Widget _buildPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.blue.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.phone_iphone, size: 72, color: Colors.blue),
          ),
          const SizedBox(height: 20),
          const Text(
            'Chọn sản phẩm để xem chi tiết',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Vào Home → Danh sách sản phẩm',
            style: TextStyle(fontSize: 13, color: Colors.blueGrey),
          ),
        ],
      ),
    );
  }

  // ==============================================================================
  // Giao diện chi tiết đầy đủ khi có sản phẩm được truyền vào
  // ==============================================================================
  Widget _buildDetail(BuildContext context, WidgetRef ref, Product product) {
    // Tính giá sau giảm từ Model getter
    final newPrice = product.total;
    final oldPrice = product.subtotal;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── 1. ẢNH SẢN PHẨM ──
          _buildProductImage(),

          // ── 2. THÔNG TIN SẢN PHẨM ──
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tên sản phẩm
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                const SizedBox(height: 8),

                // ── 3. RATING + SỐ REVIEW ──
                _buildRating(),
                const SizedBox(height: 16),

                // ── 4. GIÁ CŨ / GIÁ MỚI ──
                _buildPriceSection(oldPrice, newPrice),
                const SizedBox(height: 16),

                // Divider
                const Divider(color: Color(0xFFE0E0E0)),
                const SizedBox(height: 12),

                // ── 5. MÔ TẢ NGẮN ──
                _buildDescription(product),
                const SizedBox(height: 16), // Padding cuối body

              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Widget: Ảnh sản phẩm (hiển thị ở trung tâm, kích thước lớn) ──
  Widget _buildProductImage() {
    return Container(
      width: double.infinity,
      height: 260,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon đại diện ảnh sản phẩm
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(38),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.phone_iphone,
                size: 100,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            // Badge "New"
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '✨ New Arrival',
                style: TextStyle(
                  color: Color(0xFF1565C0),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Widget: Dòng Rating với số sao và số review ──
  Widget _buildRating() {
    return Row(
      children: [
        // 5 ngôi sao màu vàng
        ...List.generate(
          5,
          (i) => Icon(
            i < 4 ? Icons.star : Icons.star_half,
            color: const Color(0xFFFFC107),
            size: 18,
          ),
        ),
        const SizedBox(width: 6),
        const Text(
          '4.5',
          style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Color(0xFF1A1A2E)),
        ),
        const SizedBox(width: 6),
        const Text(
          '(1,284 reviews)',
          style: TextStyle(color: Colors.grey, fontSize: 13),
        ),
      ],
    );
  }

  // ── Widget: Hiển thị giá cũ (gạch ngang) và giá mới (in đậm) ──
  Widget _buildPriceSection(double oldPrice, double newPrice) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.blue.withAlpha(13),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withAlpha(51)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Giá cũ – gạch ngang
              Text(
                _fmt(oldPrice),
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: Colors.grey,
                ),
              ),
              const SizedBox(height: 2),
              // Giá mới – đậm, nổi bật
              Text(
                _fmt(newPrice),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1565C0),
                ),
              ),
            ],
          ),
          const Spacer(),
          // Badge phần trăm giảm giá
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.red.shade600,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '-${oldPrice > 0 ? ((oldPrice - newPrice) / oldPrice * 100).toStringAsFixed(0) : 0}%',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Widget: Mô tả ngắn sản phẩm ──
  Widget _buildDescription(Product product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mô tả sản phẩm',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A2E),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${product.name} là sản phẩm cao cấp với thiết kế tinh tế, '
          'hiệu năng mạnh mẽ và trải nghiệm người dùng vượt trội. '
          'Sản phẩm đi kèm bảo hành chính hãng 12 tháng, '
          'hỗ trợ đổi trả trong vòng 30 ngày nếu có lỗi từ nhà sản xuất.',
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 16),

        // Thông số kỹ thuật nhanh
        _buildSpecRow(Icons.memory, 'RAM', '8 GB'),
        _buildSpecRow(Icons.storage, 'Storage', '256 GB'),
        _buildSpecRow(Icons.battery_charging_full, 'Pin', '4500 mAh'),
        _buildSpecRow(Icons.shield_outlined, 'Bảo hành', '12 tháng'),
      ],
    );
  }

  // ── Widget: Dòng thông số kỹ thuật ──
  Widget _buildSpecRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.blue),
          const SizedBox(width: 8),
          Text(label,
              style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const Spacer(),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }

  // ==============================================================================
  // Bottom Bar chứa nút "Add to Cart" – nằm cuối body (không dùng bottomNavigationBar nữa
  // vì MainScreen đã có BottomNavigationBar chiếm chỗ đó.)
  // ==============================================================================
  Widget _buildAddToCartBar(
      BuildContext context, WidgetRef ref, Product product) {
    // Phân loại imageAsset dựa theo tên sản phẩm để CartScreen hiển thị đúng thumbnail
    final String imageAsset;
    final name = product.name.toLowerCase();
    if (name.contains('iphone') || name.contains('apple')) {
      imageAsset = 'phone';
    } else if (name.contains('samsung') || name.contains('galaxy') ||
        name.contains('pixel') || name.contains('android')) {
      imageAsset = 'android';
    } else {
      imageAsset = 'device';
    }

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(26),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: () {
              ref.read(cartProvider.notifier).addItem(
                    CartItem(
                      name: product.name,
                      price: product.total,
                      oldPrice: product.subtotal,
                      imageAsset: imageAsset,
                    ),
                  );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Đã thêm "${product.name}" vào giỏ hàng!'),
                  backgroundColor: Colors.green.shade600,
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
            icon: const Icon(Icons.shopping_cart_outlined),
            label: const Text(
              'Add to Cart',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ),
    );
  }


  // ── Tiện ích Format số tiền VNĐ ──
  String _fmt(double v) =>
      '${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},')}đ';
}
