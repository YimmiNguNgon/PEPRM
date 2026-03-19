// ==============================================================================
// File này dùng để làm gì?
//   👉 Cầu nối lưu trữ trạng thái hiển thị (State) và logic thay đổi dữ liệu (Business Logic).
// Nó thuộc layer nào trong MVVM?
//   👉 Lớp ViewModel (VM) trung tâm của cấu trúc Architecture.
// ==============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product.dart';
import '../data/product_repository.dart';

// Tại sao kế thừa từ StateNotifier<AsyncValue<List<Product>>>?
// 👉 Việc bọc tập dữ liệu Product trong AsyncValue cho phép ứng xử chính xác đối với môi trường xử lý bất đồng bộ.
// 👉 Bao gồm 3 trạng thái căn bản: 
//    1. loading() - Đang thực hiện I/O với thiết bị. 
//    2. data()    - Thành công, phân bổ Data cho UI.
//    3. error()   - Thất bại do môi trường hoặc database.
class ProductViewModel extends StateNotifier<AsyncValue<List<Product>>> {
  // Tham chiếu tới Repository để cấp thao tác xuống DB.
  final _repo = ProductRepository();

  ProductViewModel() : super(const AsyncValue.loading()) {
    // Tự động gọi hàm truy xuất dữ liệu từ DB ngay khi ViewModel được thiết lập trên RAM.
    load();
  }

  // ==================== [ACTION / LOGIC DO GIAO DIỆN KIỂM SOÁT] ====================

  // Tại sao viết hàm load()?
  // 👉 Lấy danh sách sản phẩm mới nhất từ CSDL và điều phối vào State.
  Future<void> load() async {
    // Điều phối ViewModel bằng trạng thái loading. Các Widget chứa ref.watch sẽ ngay lập tức xoay CircularProgressIndicator tương ứng.
    state = const AsyncValue.loading();
    try {
      final list = await _repo.getAll();
      // Nếu thao tác thành công, hệ thống gán kết quả bằng Data -> UI tự động chuyển sang hiển thị GridView sản phẩm.
      state = AsyncValue.data(list);
    } catch (e, st) {
      // Xác nhận lỗi nếu vòng chờ gặp ngoại lệ, cấp lỗi cho Riverpod thông báo trên giao diện lỗi hệ thống.
      state = AsyncValue.error(e, st);
    }
  }



  // ==================== [THUỘC TÍNH MỞ RỘNG (COMPUTED GETTERS)] ====================

  // Tại sao viết grandTotal và dùng maybeWhen?
  // 👉 Vì State có thể ở error/loading. Khi xảy ra ngoại trừ, hệ thống cần có giá trị fallback an toàn (mặc định return 0.0).
  // Nó dùng để làm gì? Cung cấp thuộc tính Tổng Tiền Tất Cả Sản Phẩm sử dụng hiển thị thống kê ở BottomNavigationBar.
  double get grandTotal => state.maybeWhen(
        // Lệnh fold thực thi lặp toàn danh sách để tính tổng dồn các giá trị con (product.total).
        data: (list) => list.fold(0.0, (s, p) => s + p.total),
        orElse: () => 0.0,
      );

  // Cung cấp tổng số sản phẩm trong cơ sở dữ liệu.
  int get count => state.maybeWhen(
        data: (list) => list.length,
        orElse: () => 0,
      );
}

// ==================== [KHAI BÁO RIVERPOD PROVIDER TOÀN CỤC] ====================
// Tại sao phải có biến final định tính này? 
// 👉 Là cách Riverpod xuất khẩu ViewModel ra public, định danh để cho các View dùng ref.watch(productProvider) theo dõi sự kiện của ViewModel.
final productProvider =
    StateNotifierProvider<ProductViewModel, AsyncValue<List<Product>>>(
  (ref) => ProductViewModel(),
);
