// ==============================================================================
// File này dùng để làm gì?
//   👉 Cung cấp tất cả các lệnh CRUD tới SQLite liên quan đến bảng Cart (Giỏ Hàng).
//      Đóng gói hoàn toàn logic truy xuất DB, ViewModel không cần biết về SQLite.
// Nó thuộc layer nào trong MVVM?
//   👉 Layer Repository (Data Access Layer) – trung gian giữa ViewModel và DatabaseHelper.
// Tại sao cần Repository thay vì gọi DatabaseHelper trực tiếp từ ViewModel?
//   👉 Tuân thủ nguyên tắc Single Responsibility: ViewModel chỉ quản lý State,
//      Repository chịu trách nhiệm truy cập dữ liệu. Dễ thay thế nguồn dữ liệu
//      (SQLite → API) mà không cần sửa ViewModel.
// ==============================================================================

import '../models/cart_item.dart';
import 'database_helper.dart';

class CartRepository {
  // Tham chiếu tới Singleton DatabaseHelper – đảm bảo chỉ 1 kết nối DB duy nhất.
  final _db = DatabaseHelper();

  // ── Lấy toàn bộ giỏ hàng từ DB ──
  // Tương đương: SELECT * FROM Cart ORDER BY id ASC
  Future<List<CartItem>> getAll() async {
    final rows = await _db.getCartItems();
    return rows.map((m) => CartItem.fromMap(m)).toList();
  }

  // ── Thêm 1 sản phẩm vào giỏ, trả về id được DB tự sinh ──
  // Tại sao trả về int (id)?
  // 👉 ViewModel cần gán id này vào CartItem để có thể UPDATE/DELETE chính xác sau đó.
  Future<int> insert(CartItem item) async {
    return _db.insertCartItem(item.toMap());
  }

  // ── Cập nhật số lượng sản phẩm theo id bản ghi Cart ──
  Future<void> updateQuantity(int id, int quantity) async {
    await _db.updateCartItemQuantity(id, quantity);
  }

  // ── Xóa 1 sản phẩm khỏi giỏ theo id bản ghi Cart ──
  Future<void> delete(int id) async {
    await _db.deleteCartItem(id);
  }
}
