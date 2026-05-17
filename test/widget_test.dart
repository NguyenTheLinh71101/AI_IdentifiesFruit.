import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Import project của bạn (tên ứng dụng dựa trên pubspec.yaml đang là 'ai')
import 'package:ai/main.dart'; 

void main() {
  testWidgets('App should launch and display ScannerScreen', (WidgetTester tester) async {
    // Gọi ứng dụng TraiCayVNApp của chúng ta thay vì MyApp
    await tester.pumpWidget(const TraiCayVNApp());

    // Do chúng ta đã xóa chức năng đếm số, mình sẽ đổi sang test xem app 
    // có khởi chạy thành công và hiển thị chữ 'Trái Cây VN' trên AppBar hay không
    expect(find.text('Trái Cây VN'), findsOneWidget);
  });
}