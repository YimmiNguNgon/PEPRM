// ==============================================================================
// File này dùng để làm gì?
//   👉 Cung cấp tất cả các lệnh Thực thi Trực tiếp (CRUD) tới SQLite liên quan đến Sản Phẩm.
// Nó thuộc layer nào trong MVVM?
//   👉 Layer Repository - Đóng gói logic truy xuất Database để cấp phát cho ViewModel phía trên.
// ==============================================================================

import '../models/product.dart';
import 'database_helper.dart';

class ProductRepository {
  // Biến tham chiếu tới Singleton của lớp cấu hình Data.
  final _db = DatabaseHelper();

  // Tại sao viết hàm getAll()?
  // 👉 Phục vụ việc Lấy toàn bộ bản ghi. Tương đương SQL thô: SELECT * FROM Product ORDER BY id ASC 
  // Nó dùng để làm gì? Lấy danh sách sắp xếp theo ID để hiển thị tại GridView trang chủ một cách ổn định.
  Future<List<Product>> getAll() async {
    final db = await _db.database;
    final rows = await db.query('Product', orderBy: 'id ASC');
    // Ánh xạ tập kết quả Dictionary (Map) sang đối tượng OOP.
    return rows.map((r) => Product.fromMap(r)).toList();
  }



}
