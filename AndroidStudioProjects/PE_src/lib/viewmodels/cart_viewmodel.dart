// ==============================================================================
// File này dùng để làm gì?
//   👉 Quản lý trạng thái (State) của Giỏ Hàng: tải, thêm, xóa, tăng/giảm số lượng.
//      Mọi thay đổi được đồng bộ xuống SQLite thông qua CartRepository.
// Nó thuộc layer nào trong MVVM?
//   👉 Lớp ViewModel (VM) – chỉ chứa Business Logic và State, KHÔNG truy xuất DB trực tiếp.
//      Truy xuất DB được uỷ thác hoàn toàn cho CartRepository (Data Access Layer).
// ==============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';
import '../data/cart_repository.dart';

// ==============================================================================
// CartViewModel: StateNotifier quản lý danh sách CartItem.
// Tại sao dùng StateNotifier<List<CartItem>>?
// 👉 Mỗi khi state thay đổi (thêm/xóa/sửa), Riverpod tự động notify tất cả
//    widget đang watch cartProvider để rebuild UI.
// Tại sao nhận CartRepository qua constructor (Dependency Injection)?
// 👉 Tách biệt hoàn toàn ViewModel khỏi nguồn dữ liệu cụ thể → dễ test và bảo trì.
// ==============================================================================
class CartViewModel extends StateNotifier<List<CartItem>> {
  final CartRepository _repo;

  // Khởi tạo với danh sách rỗng – dữ liệu thực tải qua loadFromDb().
  CartViewModel(this._repo) : super([]);

  // ==================== [TẢI DỮ LIỆU TỪ SQLITE] ====================
  // Gọi ngay sau khi Provider được tạo để đồng bộ state với DB.
  Future<void> loadFromDb() async {
    state = await _repo.getAll();
  }

  // ==================== [TĂNG SỐ LƯỢNG] ====================
  // Tại sao tạo List mới thay vì sửa trực tiếp?
  // 👉 Riverpod StateNotifier chỉ phát hiện thay đổi khi `state` được gán
  //    Object MỚI (immutable pattern). Sửa item trực tiếp → UI không rebuild.
  Future<void> increment(int index) async {
    final item = state[index];
    final newQty = item.quantity + 1;

    // Uỷ thác ghi DB cho Repository – ViewModel không biết SQL là gì.
    if (item.id != null) await _repo.updateQuantity(item.id!, newQty);

    final updated = [...state];
    updated[index] = item.copyWith(quantity: newQty);
    state = updated;
  }

  // ==================== [GIẢM SỐ LƯỢNG] ====================
  // quantity tối thiểu là 1 – muốn xóa thì dùng nút X (remove).
  Future<void> decrement(int index) async {
    final item = state[index];
    if (item.quantity <= 1) return;

    final newQty = item.quantity - 1;
    if (item.id != null) await _repo.updateQuantity(item.id!, newQty);

    final updated = [...state];
    updated[index] = item.copyWith(quantity: newQty);
    state = updated;
  }

  // ==================== [XÓA SẢN PHẨM] ====================
  Future<void> remove(int index) async {
    final item = state[index];
    if (item.id != null) await _repo.delete(item.id!);

    final updated = [...state];
    updated.removeAt(index);
    state = updated;
  }

  // ==================== [THÊM VÀO GIỎ] ====================
  // Nếu sản phẩm đã có trong giỏ → tăng số lượng (tránh trùng lặp).
  // Nếu chưa có → insert vào DB và thêm vào state.
  Future<void> addItem(CartItem newItem) async {
    final existing = state.indexWhere((i) => i.name == newItem.name);
    if (existing != -1) {
      await increment(existing);
    } else {
      // Repository trả về id được DB tự sinh → gán vào CartItem trong state.
      final insertedId = await _repo.insert(newItem);
      state = [...state, newItem.copyWith(id: insertedId)];
    }
  }

  // ==================== [COMPUTED GETTERS] ====================

  /// Tổng tiền chưa giảm (Subtotal = oldPrice × quantity).
  double get subtotal =>
      state.fold(0.0, (sum, item) => sum + item.oldPrice * item.quantity);

  /// Tổng tiền tiết kiệm được (Discount = (oldPrice - price) × quantity).
  double get discount =>
      state.fold(0.0, (sum, item) =>
          sum + (item.oldPrice - item.price) * item.quantity);

  /// Tổng tiền thanh toán thực tế (Total = price × quantity).
  double get total =>
      state.fold(0.0, (sum, item) => sum + item.price * item.quantity);

  /// Tổng số lượng item trong giỏ (dùng cho badge trên BottomNav).
  int get itemCount =>
      state.fold(0, (sum, item) => sum + item.quantity);
}

// ==================== [RIVERPOD PROVIDER] ====================
// Tại sao khởi tạo CartRepository bên trong Provider lambda?
// 👉 Provider là nơi duy nhất biết cách "lắp ráp" (wiring) ViewModel + Repository.
//    View và ViewModel không cần biết CartRepository được tạo thế nào.
final cartProvider = StateNotifierProvider<CartViewModel, List<CartItem>>(
  (ref) {
    final vm = CartViewModel(CartRepository());
    vm.loadFromDb(); // Tải dữ liệu giỏ hàng từ SQLite ngay khi Provider khởi tạo.
    return vm;
  },
);
