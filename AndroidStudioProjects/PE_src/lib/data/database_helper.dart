// ==============================================================================
// File này dùng để làm gì?
//   👉 Cấu hình Database SQLite, tự động khởi tạo Bảng (Table) và gán dữ liệu mẫu lần đầu tiên.
//      Bao gồm bảng Product (quản lý sản phẩm) và bảng Cart (giỏ hàng người dùng).
// Nó thuộc layer nào trong MVVM?
//   👉 Lớp Data Source thuộc tầng hạ tầng (Infrastructure) hỗ trợ trực tiếp cho Repository.
// ==============================================================================

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // Singleton Pattern – đảm bảo chỉ có 1 kết nối DB duy nhất trong toàn bộ app.
  static final DatabaseHelper _instance = DatabaseHelper._();
  static Database? _db;

  factory DatabaseHelper() => _instance;
  DatabaseHelper._();

  // Getter bất đồng bộ – khởi tạo DB lần đầu nếu chưa có.
  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'product.db');
    // version: 3 – Bổ sung thêm nhiều dữ liệu seed mẫu cho bảng Product
    return openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Tạo schema khi cài app lần đầu (version = 3).
  Future<void> _onCreate(Database db, int version) async {
    // ── Bảng Product ──
    await db.execute('''
      CREATE TABLE Product (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        name         TEXT    NOT NULL,
        price        REAL    NOT NULL,
        quantity     INTEGER NOT NULL,
        discountRate REAL    NOT NULL DEFAULT 0
      )
    ''');

    // Seed data mẫu cho bảng Product (thêm nhiều sản phẩm hơn)
    await db.insert('Product', {'name': 'Laptop Dell XPS 15', 'price': 35000000.0, 'quantity': 3, 'discountRate': 10.0});
    await db.insert('Product', {'name': 'Chuột Logitech MX Master 3S', 'price': 2500000.0, 'quantity': 20, 'discountRate': 5.0});
    await db.insert('Product', {'name': 'Bàn phím cơ Keychron Q1', 'price': 3800000.0, 'quantity': 15, 'discountRate': 0.0});
    await db.insert('Product', {'name': 'Màn hình LG 27" 4K', 'price': 8500000.0, 'quantity': 8, 'discountRate': 8.0});
    await db.insert('Product', {'name': 'iPhone 15 Pro Max 256GB', 'price': 29990000.0, 'quantity': 10, 'discountRate': 5.0});
    await db.insert('Product', {'name': 'Samsung Galaxy S24 Ultra', 'price': 31490000.0, 'quantity': 12, 'discountRate': 12.0});
    await db.insert('Product', {'name': 'Apple iPad Pro M2 11"', 'price': 22990000.0, 'quantity': 6, 'discountRate': 4.0});
    await db.insert('Product', {'name': 'Tai nghe AirPods Pro Gen 2', 'price': 5800000.0, 'quantity': 30, 'discountRate': 15.0});
    await db.insert('Product', {'name': 'Tai nghe Sony WH-1000XM5', 'price': 7490000.0, 'quantity': 14, 'discountRate': 10.0});
    await db.insert('Product', {'name': 'MacBook Air M3 15"', 'price': 32990000.0, 'quantity': 4, 'discountRate': 3.0});
    await db.insert('Product', {'name': 'Google Pixel 8 Pro', 'price': 24500000.0, 'quantity': 7, 'discountRate': 6.0});
    await db.insert('Product', {'name': 'Đồng hồ Apple Watch Series 9', 'price': 10490000.0, 'quantity': 18, 'discountRate': 8.0});

    // ── Bảng Cart ──
    // Lưu giỏ hàng của người dùng trên thiết bị (local persistence).
    // Tại sao lưu oldPrice riêng?
    // 👉 Giá gốc dùng để hiển thị gạch ngang và tính discount, không suy ra được từ Product.
    await db.execute('''
      CREATE TABLE Cart (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        name       TEXT    NOT NULL,
        price      REAL    NOT NULL,
        oldPrice   REAL    NOT NULL,
        imageAsset TEXT    NOT NULL,
        quantity   INTEGER NOT NULL DEFAULT 1
      )
    ''');
  }

  /// Chạy khi DB đã tồn tại với version cũ hơn (upgrade từ v1 lên v2).
  /// Tại sao cần onUpgrade?
  /// 👉 Nếu user đã cài app với DB version 1 (chưa có bảng Cart),
  ///    ta cần tạo thêm bảng Cart mà không xóa dữ liệu Product đã có.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS Cart (
          id         INTEGER PRIMARY KEY AUTOINCREMENT,
          name       TEXT    NOT NULL,
          price      REAL    NOT NULL,
          oldPrice   REAL    NOT NULL,
          imageAsset TEXT    NOT NULL,
          quantity   INTEGER NOT NULL DEFAULT 1
        )
      ''');
    }
    if (oldVersion < 3) {
      // Version 3: Xóa bảng Product cũ và chèn dữ liệu mẫu mới (12 sản phẩm).
      await db.execute('DROP TABLE IF EXISTS Product');
      await db.execute('''
        CREATE TABLE Product (
          id           INTEGER PRIMARY KEY AUTOINCREMENT,
          name         TEXT    NOT NULL,
          price        REAL    NOT NULL,
          quantity     INTEGER NOT NULL,
          discountRate REAL    NOT NULL DEFAULT 0
        )
      ''');
      await db.insert('Product', {'name': 'Laptop Dell XPS 15', 'price': 35000000.0, 'quantity': 3, 'discountRate': 10.0});
      await db.insert('Product', {'name': 'Chuột Logitech MX Master 3S', 'price': 2500000.0, 'quantity': 20, 'discountRate': 5.0});
      await db.insert('Product', {'name': 'Bàn phím cơ Keychron Q1', 'price': 3800000.0, 'quantity': 15, 'discountRate': 0.0});
      await db.insert('Product', {'name': 'Màn hình LG 27" 4K', 'price': 8500000.0, 'quantity': 8, 'discountRate': 8.0});
      await db.insert('Product', {'name': 'iPhone 15 Pro Max 256GB', 'price': 29990000.0, 'quantity': 10, 'discountRate': 5.0});
      await db.insert('Product', {'name': 'Samsung Galaxy S24 Ultra', 'price': 31490000.0, 'quantity': 12, 'discountRate': 12.0});
      await db.insert('Product', {'name': 'Apple iPad Pro M2 11"', 'price': 22990000.0, 'quantity': 6, 'discountRate': 4.0});
      await db.insert('Product', {'name': 'Tai nghe AirPods Pro Gen 2', 'price': 5800000.0, 'quantity': 30, 'discountRate': 15.0});
      await db.insert('Product', {'name': 'Tai nghe Sony WH-1000XM5', 'price': 7490000.0, 'quantity': 14, 'discountRate': 10.0});
      await db.insert('Product', {'name': 'MacBook Air M3 15"', 'price': 32990000.0, 'quantity': 4, 'discountRate': 3.0});
      await db.insert('Product', {'name': 'Google Pixel 8 Pro', 'price': 24500000.0, 'quantity': 7, 'discountRate': 6.0});
      await db.insert('Product', {'name': 'Đồng hồ Apple Watch Series 9', 'price': 10490000.0, 'quantity': 18, 'discountRate': 8.0});
    }
  }

  // ============================================================
  // CART CRUD OPERATIONS
  // ============================================================

  /// Lấy toàn bộ danh sách sản phẩm trong giỏ hàng.
  Future<List<Map<String, dynamic>>> getCartItems() async {
    final db = await database;
    return db.query('Cart', orderBy: 'id ASC');
  }

  /// Thêm 1 sản phẩm mới vào giỏ hàng, trả về id được tạo tự động.
  Future<int> insertCartItem(Map<String, dynamic> item) async {
    final db = await database;
    return db.insert('Cart', item);
  }

  /// Cập nhật số lượng của 1 sản phẩm trong giỏ (theo id bản ghi Cart).
  Future<void> updateCartItemQuantity(int id, int quantity) async {
    final db = await database;
    await db.update(
      'Cart',
      {'quantity': quantity},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Xóa 1 sản phẩm khỏi giỏ hàng theo id bản ghi Cart.
  Future<void> deleteCartItem(int id) async {
    final db = await database;
    await db.delete('Cart', where: 'id = ?', whereArgs: [id]);
  }

  /// Tìm bản ghi Cart theo tên sản phẩm (để kiểm tra đã tồn tại chưa).
  Future<Map<String, dynamic>?> findCartItemByName(String name) async {
    final db = await database;
    final rows = await db.query('Cart', where: 'name = ?', whereArgs: [name]);
    return rows.isEmpty ? null : rows.first;
  }
}
