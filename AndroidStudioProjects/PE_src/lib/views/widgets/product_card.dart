// ==============================================================================
// File này dùng để làm gì?
//   👉 Widget thẻ sản phẩm trong GridView. Khi tap, gọi callback `onSelectProduct`
//      thay vì Navigator.push() để đảm bảo BottomNavigationBar luôn hiển thị.
//      Hiển thị thumbnail ảnh sản phẩm (gradient + icon) bên trái mỗi card.
// Nó thuộc layer nào trong MVVM?
//   👉 View – Component Reusable tái sử dụng được.
// ==============================================================================

import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../viewmodels/product_viewmodel.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final ProductViewModel vm;
  final BuildContext context;

  // Callback khi người dùng tap vào card để xem chi tiết sản phẩm.
  // Nullable: nếu không truyền vào thì không có hành động nào xảy ra.
  final void Function(Product product)? onSelectProduct;

  const ProductCard({
    super.key,
    required this.product,
    required this.vm,
    required this.context,
    this.onSelectProduct,
  });

  @override
  Widget build(BuildContext ctx) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        // Tại sao gọi callback thay vì Navigator.push()?
        // 👉 Navigator.push() tạo Route mới che khuất BottomNavigationBar.
        //    Callback truyền lên MainScreen → đổi tab → BottomNav luôn hiện.
        onTap: () => onSelectProduct?.call(product),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              // ── Thumbnail ảnh sản phẩm ──
              _buildThumbnail(),
              const SizedBox(width: 12),

              // ── Tên + Giá + Discount ──
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Giá: ${_fmt(product.price)}  |  SL: ${product.quantity}',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    Text(
                      'Discount: ${product.discountRate}%  |  Total: ${_fmt(product.total)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),


            ],
          ),
        ),
      ),
    );
  }

  // ==============================================================================
  // Widget thumbnail ảnh sản phẩm
  // Phân loại dựa theo tên: iPhone → xanh dương, Samsung/Android → tím, khác → xanh lá
  // ==============================================================================
  Widget _buildThumbnail() {
    final name = product.name.toLowerCase();
    final List<Color> colors;
    final IconData icon;

    if (name.contains('iphone') || name.contains('apple')) {
      colors = const [Color(0xFF1565C0), Color(0xFF42A5F5)];
      icon = Icons.phone_iphone;
    } else if (name.contains('samsung') || name.contains('galaxy') ||
        name.contains('pixel') || name.contains('android')) {
      colors = const [Color(0xFF6A1B9A), Color(0xFFAB47BC)];
      icon = Icons.android;
    } else {
      colors = const [Color(0xFF00695C), Color(0xFF4DB6AC)];
      icon = Icons.devices;
    }

    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: colors.last.withAlpha(80),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 28),
    );
  }

  String _fmt(double v) =>
      '${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},')}đ';
}
