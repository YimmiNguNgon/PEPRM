// ==============================================================================
// File này dùng để làm gì?
//   👉 Đây là file cấu hình khởi chạy (entry point) của toàn bộ ứng dụng Flutter.
// Nó thuộc layer nào trong MVVM?
//   👉 Không thuộc layer cụ thể trong MVVM, đóng vai trò khởi tạo ứng dụng và các cấu hình cốt lõi.
// ==============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'views/main_screen.dart';

void main() {
  // Tại sao viết dòng này?
  // 👉 runApp() là hàm bắt buộc để khởi động vòng đời của Flutter framework.
  // 👉 ProviderScope: Khởi tạo phạm vi (scope) chứa tất cả các State của Riverpod.
  // Nó dùng để làm gì?
  // 👉 Cho phép các Provider (như productProvider) tồn tại và có thể được truy cập từ bất kỳ màn hình nào.
  // Nếu bỏ nó thì chuyện gì xảy ra?
  // 👉 Ứng dụng sẽ văng lỗi (crash) ngay khi khởi chạy do các Widget không tìm thấy môi trường của Riverpod để đọc state.
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MaterialApp cung cấp các Material Design component cơ bản và cấu hình định tuyến (routing).
    return const MaterialApp(
      title: 'Product App',
      // Tại sao viết dòng này? 
      // 👉 Để ẩn nhãn "DEBUG" mặc định ở góc phải màn hình trong môi trường dev.
      debugShowCheckedModeBanner: false,

      // Điểm neo màn hình đầu tiên khi app vừa mở lên: MainScreen chứa BottomNavigationBar.
      home: MainScreen(),
    );
  }
}
