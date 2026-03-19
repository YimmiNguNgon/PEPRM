// ==============================================================================
// File này dùng để làm gì?
//   👉 Định nghĩa cấu trúc dữ liệu của một Dòng Sản Phẩm trong Giỏ Hàng (Entity).
// Nó thuộc layer nào trong MVVM?
//   👉 Lớp Model (M) – Nơi biểu diễn dữ liệu, tách biệt hoàn toàn khỏi UI và logic.
// Tại sao tách riêng thay vì dùng lại Product?
//   👉 CartItem cần thêm các thuộc tính riêng như `oldPrice` (giá gốc để hiển thị
//      gạch ngang) và `imageAsset` (nhận dạng icon). Quantity ở đây là số lượng
//      người dùng chọn mua, độc lập với quantity tồn kho trong Product.
// ==============================================================================

class CartItem {
  final int? id;           // ID bản ghi trong bảng Cart SQLite (null khi chưa lưu)
  final String name;       // Tên sản phẩm
  final double price;      // Giá hiện tại (sau giảm)
  final double oldPrice;   // Giá gốc (trước giảm) – để hiển thị gạch ngang và tính discount
  final String imageAsset; // Tên icon đại diện ('phone', 'android', 'device')
  final int quantity;      // Số lượng trong giỏ (immutable – dùng copyWith để thay đổi)

  const CartItem({
    this.id,
    required this.name,
    required this.price,
    required this.oldPrice,
    required this.imageAsset,
    this.quantity = 1,
  });

  // ==================== [IMMUTABLE COPY] ====================
  // Tại sao dùng copyWith thay vì gán trực tiếp?
  // 👉 CartItem là immutable (final fields). Riverpod chỉ phát hiện thay đổi
  //    khi state được gán Object MỚI → copyWith tạo bản sao với giá trị mới.
  CartItem copyWith({int? id, int? quantity}) => CartItem(
        id: id ?? this.id,
        name: name,
        price: price,
        oldPrice: oldPrice,
        imageAsset: imageAsset,
        quantity: quantity ?? this.quantity,
      );

  // ==================== [MAPPING DỮ LIỆU VỚI SQLITE] ====================

  // Tại sao viết toMap()?
  // 👉 SQLite chỉ nhận dữ liệu dạng Map<String, dynamic>.
  //    Không ghi 'id' vì SQLite tự sinh qua AUTOINCREMENT.
  Map<String, dynamic> toMap() => {
        'name': name,
        'price': price,
        'oldPrice': oldPrice,
        'imageAsset': imageAsset,
        'quantity': quantity,
      };

  // Tại sao viết factory fromMap()?
  // 👉 Khi SELECT từ SQLite, kết quả trả về dạng List<Map>.
  //    fromMap() chuyển Map → CartItem để dùng trong code Dart.
  factory CartItem.fromMap(Map<String, dynamic> m) => CartItem(
        id: m['id'] as int?,
        name: m['name'] as String,
        price: (m['price'] as num).toDouble(),
        oldPrice: (m['oldPrice'] as num).toDouble(),
        imageAsset: m['imageAsset'] as String,
        quantity: m['quantity'] as int,
      );
}
