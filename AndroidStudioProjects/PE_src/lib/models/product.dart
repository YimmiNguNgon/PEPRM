// ==============================================================================
// File này dùng để làm gì?
//   👉 Định nghĩa cấu trúc dữ liệu của một Sản Phẩm (Entity), chứa các thuộc tính và công thức tính toán.
// Nó thuộc layer nào trong MVVM?
//   👉 Lớp Model (M) - Nơi biểu diễn dữ liệu.
// ==============================================================================

class Product {
  // Tại sao viết (int? id) có dấu hỏi chấm?
  // 👉 Vì đối với bản ghi mới chuẩn bị Insert xuống SQLite, ID chưa tồn tại (do CSDL sẽ tự động tạo thông qua AUTOINCREMENT).
  // Nếu bỏ dấu `?` thì chuyện gì xảy ra? 
  // 👉 Trình biên dịch Dart sẽ bắt buộc phải gán ID ngay từ đầu, gây lỗi hoặc xung đột dữ liệu khi Insert bản ghi mới.
  final int? id;
  
  final String name;
  final double price;       // Đơn giá
  final int quantity;       // Số lượng
  final double discountRate; // Khuyến mãi (%) từ 0-100

  Product({
    this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.discountRate,
  });

  // ==================== [CÁC TÍNH TOÁN PHÁI SINH] ====================
  // Tại sao dùng getter (get) thay vì khai báo biến tĩnh (final double subtotal;)?
  // 👉 Để các giá trị này luôn được tính toán tự động dựa trên `price`, `quantity`, và `discountRate` tại thời điểm gọi.
  // Nó dùng để làm gì? 
  // 👉 Chuẩn hóa logic tính toán ở duy nhất 1 nơi (Model), tránh việc View tự nhân chia cộng trừ thủ công.
  // Nếu bỏ nó thì chuyện gì xảy ra? 
  // 👉 Phải lặp lại công thức tính tại mọi View có hiển thị tổng tiền, khó bảo trì và dễ gây sai lệch dữ liệu.

  // Subtotal (Tổng số tiền cơ bản)
  double get subtotal => price * quantity;
  
  // Discount (Số tiền được giảm)
  double get discount => subtotal * discountRate / 100;
  
  // Total (Tổng tiền cần thanh toán sau giảm)
  double get total => subtotal - discount;


  // ==================== [MAPPING DỮ LIỆU VỚI SQLITE] ====================
  
  // Tại sao viết hàm toMap()? 
  // 👉 SQLite chỉ nhận dữ liệu lưu dưới dạng Dictionary hoặc Map.
  // Nó dùng để làm gì? 
  // 👉 Chuyển đổi đối tượng Product (Dart Object) thành dạng Map<String, dynamic> để sử dụng trong lệnh `db.insert` hoặc `db.update`.
  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'price': price,
        'quantity': quantity,
        'discountRate': discountRate,
      };

  // Tại sao viết factory fromMap()?
  // 👉 Khi truy vấn (SELECT) từ SQLite, kết quả luôn trả về dạng danh sách các Map.
  // Nó dùng để làm gì?
  // 👉 Trích xuất các trường từ Map và khởi tạo đối tượng Product tương ứng để sử dụng trong code Dart.
  factory Product.fromMap(Map<String, dynamic> m) => Product(
        id: m['id'] as int?,
        name: m['name'] as String,
        // Ép kiểu qua num (thừa kế chung của int và double) sau đó cast thành double để đảm bảo an toàn nếu SQLite lưu số nguyên.
        price: (m['price'] as num).toDouble(),
        quantity: m['quantity'] as int,
        discountRate: (m['discountRate'] as num).toDouble(),
      );
}
