// ==============================================================================
// File này dùng để làm gì?
//   👉 Màn hình Giỏ Hàng (Cart Screen):
//      - Hiển thị danh sách sản phẩm dưới dạng GridView
//        (1 cột khi màn hình dọc, 2 cột khi màn hình ngang).
//      - Subtotal / Discount / Total + nút Checkout CỐ ĐỊNH phía cuối.
//      - Khi tăng/giảm số lượng → cập nhật SQLite đồng thời rebuild UI.
// Nó thuộc layer nào trong MVVM?
//   👉 Thuộc lớp View (V) – Phản chiếu State từ CartViewModel lên giao diện.
// ==============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';
import '../viewmodels/cart_viewmodel.dart';

// Tại sao dùng ConsumerStatefulWidget thay vì ConsumerWidget?
// 👉 Cần quản lý ScrollController (khởi tạo + dispose) trong State để gắn vào
//    Scrollbar + GridView, hiển thị thanh cuộn đúng cách.
class CartScreen extends ConsumerStatefulWidget {
  // Callback được MainScreen truyền xuống để chuyển về tab Home (index 0).
  final VoidCallback? onGoToHome;
  // Callback được MainScreen truyền xuống để chuyển về tab Product Detail (index 1).
  final VoidCallback? onGoToProductDetail;

  const CartScreen({
    super.key,
    this.onGoToHome,
    this.onGoToProductDetail,
  });

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  // ScrollController dùng để kết nối Scrollbar với GridView.
  // Tại sao phải dispose()?
  // 👉 Tránh memory leak – controller giữ tham chiếu đến scroll position,
  //    nếu không dispose sẽ rò rỉ bộ nhớ khi widget bị hủy.
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Truy cập các callback từ widget cha thông qua `widget.`
  VoidCallback? get onGoToHome => widget.onGoToHome;
  VoidCallback? get onGoToProductDetail => widget.onGoToProductDetail;

  @override
  Widget build(BuildContext context) {
    final cartItems = ref.watch(cartProvider);
    final vm = ref.read(cartProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Row(
          children: [
            const Text(
              'Giỏ hàng',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            // Badge tổng số lượng sản phẩm
            if (cartItems.isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${vm.itemCount}',
                  style: const TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,

        // ── Nút điều hướng trên AppBar ──
        actions: [
          // Nút về Home
          IconButton(
            tooltip: 'Về trang chủ',
            icon: const Icon(Icons.home_outlined),
            onPressed: onGoToHome,
          ),
          // Nút về Product Detail
          IconButton(
            tooltip: 'Xem chi tiết sản phẩm',
            icon: const Icon(Icons.phone_iphone_outlined),
            onPressed: onGoToProductDetail,
          ),
        ],
      ),

      // ── BODY ──
      body: cartItems.isEmpty
          ? _buildEmptyCart(context)
          : Column(
              children: [
                // GridView cuộn – chiếm phần lớn màn hình
                Expanded(
                  child: _buildGrid(context, ref, cartItems, vm),
                ),

                // Phần tổng tiền CỐ ĐỊNH phía cuối (không cuộn cùng GridView)
                _buildSummaryAndCheckout(context, vm),
              ],
            ),
    );
  }

  // ==============================================================================
  // Widget giỏ trống
  // ==============================================================================
  Widget _buildEmptyCart(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.blue.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_cart_outlined,
              size: 72,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Giỏ hàng trống',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Hãy thêm sản phẩm vào giỏ hàng',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          // Nút nhanh về Home khi giỏ trống
          ElevatedButton.icon(
            onPressed: onGoToHome,
            icon: const Icon(Icons.home_outlined),
            label: const Text('Về trang chủ'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================================================
  // GridView danh sách sản phẩm trong giỏ
  // Tại sao dùng OrientationBuilder?
  // 👉 Để phát hiện hướng màn hình: portrait → 1 cột, landscape → 2 cột.
  // ==============================================================================
  Widget _buildGrid(BuildContext context, WidgetRef ref,
      List<CartItem> cartItems, CartViewModel vm) {
    return OrientationBuilder(
      builder: (context, orientation) {
        // portrait: 1 cột, landscape: 2 cột
        final crossAxisCount =
            orientation == Orientation.portrait ? 1 : 2;

        // Tại sao bọc GridView trong Scrollbar?
        // 👉 Scrollbar hiển thị thanh cuộn thị giác ở mép phải màn hình,
        //    giúp người dùng biết còn nội dung bên dưới cần cuộn.
        // Tại sao cần controller khớp với GridView?
        // 👉 Scrollbar cần biết vị trí cuộn hiện tại → phải share cùng 1 controller.
        return Scrollbar(
          controller: _scrollController,
          thumbVisibility: true,   // Luôn hiển thị thanh cuộn (không ẩn sau vài giây)
          thickness: 4,
          radius: const Radius.circular(8),
          child: GridView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            // Tại sao dùng AlwaysScrollableScrollPhysics?
            // 👉 Mặc định GridView không cuộn được khi nội dung vừa khít màn hình.
            //    AlwaysScrollableScrollPhysics buộc scroll hoạt động mọi lúc
            //    (kéo để làm mới – pull-to-refresh, hoặc UX nhất quán).
            physics: const AlwaysScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              // portrait → card rộng toàn màn hình nên childAspectRatio lớn hơn
              // landscape → card hẹp hơn, giảm tỷ lệ để không bị cắt nội dung
              childAspectRatio: orientation == Orientation.portrait ? 2.6 : 2.2,
            ),
            itemCount: cartItems.length,
            itemBuilder: (context, index) {
              return _buildCartItemCard(context, ref, cartItems[index], index, vm);
            },
          ),
        );
      },
    );
  }

  // ==============================================================================
  // Widget: Card 1 sản phẩm trong GridView giỏ hàng
  // ==============================================================================
  Widget _buildCartItemCard(BuildContext context, WidgetRef ref,
      CartItem item, int index, CartViewModel vm) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: [
            // ── Ảnh thumbnail ──
            _buildProductThumbnail(item.imageAsset, item.name),
            const SizedBox(width: 10),

            // ── Tên + Giá ──
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF1A1A2E),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  // Giá gốc – gạch ngang
                  Text(
                    _fmt(item.oldPrice),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                      decoration: TextDecoration.lineThrough,
                      decorationColor: Colors.grey,
                    ),
                  ),
                  // Giá mới – in đậm, màu xanh
                  Text(
                    _fmt(item.price),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),

            // ── Nút xóa + Quantity control ──
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Nút xóa (icon X đỏ)
                GestureDetector(
                  onTap: () => vm.remove(index),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.red.withAlpha(26),
                      shape: BoxShape.circle,
                    ),
                    child:
                        const Icon(Icons.close, size: 16, color: Colors.red),
                  ),
                ),

                // Quantity control: ( - ) [ số ] ( + )
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F4FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Nút giảm – chỉ active khi quantity > 1
                      _qtyButton(
                        icon: Icons.remove,
                        onTap: () => vm.decrement(index),
                        enabled: item.quantity > 1,
                      ),
                      // Hiển thị số lượng
                      SizedBox(
                        width: 28,
                        child: Text(
                          '${item.quantity}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      // Nút tăng
                      _qtyButton(
                        icon: Icons.add,
                        onTap: () => vm.increment(index),
                        enabled: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Widget nút tăng/giảm số lượng ──
  Widget _qtyButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool enabled,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: enabled ? Colors.blue : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 14, color: Colors.white),
      ),
    );
  }

  // ==============================================================================
  // Widget thumbnail ảnh sản phẩm (gradient + icon thay cho ảnh thực)
  // ==============================================================================
  Widget _buildProductThumbnail(String imageAsset, String productName) {
    final isIphone = imageAsset == 'phone' ||
        productName.toLowerCase().contains('iphone') ||
        productName.toLowerCase().contains('apple');
    final isAndroid = imageAsset == 'android' ||
        productName.toLowerCase().contains('samsung') ||
        productName.toLowerCase().contains('galaxy') ||
        productName.toLowerCase().contains('pixel');

    final List<Color> gradientColors;
    final IconData iconData;
    if (isIphone) {
      gradientColors = const [Color(0xFF1565C0), Color(0xFF42A5F5)];
      iconData = Icons.phone_iphone;
    } else if (isAndroid) {
      gradientColors = const [Color(0xFF6A1B9A), Color(0xFFAB47BC)];
      iconData = Icons.android;
    } else {
      gradientColors = const [Color(0xFF00695C), Color(0xFF4DB6AC)];
      iconData = Icons.devices;
    }

    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: gradientColors.last.withAlpha(80),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Icon(iconData, color: Colors.white, size: 30),
      ),
    );
  }

  // ==============================================================================
  // Widget CỐ ĐỊNH phía cuối: Subtotal / Discount / Total + nút Checkout
  // Tại sao đặt bên ngoài GridView (không cuộn)?
  // 👉 Yêu cầu: thông tin tổng tiền và nút Checkout luôn hiển thị,
  //    người dùng không cần cuộn xuống để xem tổng hoặc nhấn Checkout.
  // ==============================================================================
  Widget _buildSummaryAndCheckout(BuildContext context, CartViewModel vm) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Subtotal ──
              _summaryRow('Subtotal', _fmt(vm.subtotal)),
              const SizedBox(height: 6),
              // ── Discount ──
              _summaryRow(
                'Discount',
                '-${_fmt(vm.discount)}',
                valueColor: Colors.red.shade600,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Divider(height: 1),
              ),
              // ── Total ──
              _summaryRow(
                'Total',
                _fmt(vm.total),
                bold: true,
                labelFontSize: 16,
                valueFontSize: 20,
                valueColor: Colors.blue.shade700,
              ),
              const SizedBox(height: 12),

              // ── Nút Checkout ──
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => _showCheckoutDialog(context, vm),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.payment_outlined),
                      SizedBox(width: 8),
                      Text(
                        'Checkout',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Dòng label – value trong phần tổng tiền ──
  Widget _summaryRow(
    String label,
    String value, {
    bool bold = false,
    double labelFontSize = 14,
    double valueFontSize = 14,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: labelFontSize,
            color: bold ? const Color(0xFF1A1A2E) : Colors.grey,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: valueFontSize,
            fontWeight: bold ? FontWeight.bold : FontWeight.w500,
            color: valueColor ?? const Color(0xFF1A1A2E),
          ),
        ),
      ],
    );
  }

  // ── Dialog xác nhận Checkout ──
  void _showCheckoutDialog(BuildContext context, CartViewModel vm) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xác nhận đặt hàng',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text(
            'Tổng thanh toán: ${_fmt(vm.total)}\nBạn có muốn tiếp tục?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Đặt hàng'),
          ),
        ],
      ),
    );
  }

  // ── Tiện ích định dạng số tiền VNĐ ──
  String _fmt(double v) =>
      '${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},')}đ';
}
