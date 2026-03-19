// ==============================================================================
// File này dùng để làm gì?
//   👉 Hiển thị danh sách sản phẩm. Khi người dùng tap vào 1 sản phẩm,
//      gọi callback `onSelectProduct` thay vì Navigator.push() để BottomNav
//      không bị che khuất.
// Nó thuộc layer nào trong MVVM?
//   👉 View (V) – quan sát và phản chiếu dữ liệu từ ProductViewModel.
// ==============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product.dart';
import '../viewmodels/product_viewmodel.dart';
import 'widgets/product_card.dart';


class ProductListScreen extends ConsumerWidget {
  // Callback khi người dùng chọn 1 sản phẩm để xem chi tiết.
  // Tại sao dùng callback thay vì Navigator.push(ProductDetailScreen)?
  // 👉 Navigator.push() tạo Route mới che BottomNavigationBar.
  //    Gọi callback → MainScreen xử lý đổi tab → BottomNav luôn hiện.
  final void Function(Product product)? onSelectProduct;

  const ProductListScreen({super.key, this.onSelectProduct});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(productProvider);
    final vm    = ref.read(productProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách sản phẩm'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.home),
          // Quay về MainScreen (pop ProductListScreen khỏi stack)
          onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: state.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error:   (e, _) => Center(child: Text('Lỗi: $e')),
              data:    (products) => _buildGrid(context, products, vm),
            ),
          ),
          _buildTotalBar(context, state),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context, List<Product> products, ProductViewModel vm) {
    if (products.isEmpty) {
      return const Center(child: Text('Chưa có sản phẩm nào.'));
    }
    return OrientationBuilder(
      builder: (_, orientation) {
        final cols = orientation == Orientation.portrait ? 1 : 2;
        return GridView.builder(
          padding: const EdgeInsets.all(8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisExtent: 100,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: products.length,
          itemBuilder: (_, i) => ProductCard(
            product: products[i],
            vm: vm,
            context: context,
            // Truyền callback xuống ProductCard
            onSelectProduct: onSelectProduct,
          ),
        );
      },
    );
  }

  Widget _buildTotalBar(BuildContext context, AsyncValue<List<Product>> state) {
    final count = state.maybeWhen(data: (l) => l.length, orElse: () => 0);
    final grandTotal = state.maybeWhen(
      data: (l) => l.fold(0.0, (s, p) => s + p.total),
      orElse: () => 0.0,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        border: const Border(top: BorderSide(color: Colors.black12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tổng: $count sản phẩm',
              style: const TextStyle(fontSize: 13, color: Colors.grey)),
          Text(
            'Grand Total: ${_fmt(grandTotal)}',
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue),
          ),
        ],
      ),
    );
  }


  String _fmt(double v) =>
      '${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},')}đ';
}
