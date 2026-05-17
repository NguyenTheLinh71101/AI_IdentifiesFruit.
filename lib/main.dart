import 'package:flutter/material.dart';
import 'package:camera/camera.dart'; // Đã thêm import thư viện camera
import 'core/theme/app_colors.dart';
import 'features/scanner/presentation/scanner_screen.dart';

// Khai báo biến toàn cục để lưu danh sách camera
List<CameraDescription> cameras = [];

// Đổi hàm main thành async để đợi khởi tạo camera
Future<void> main() async {
  // Bắt buộc phải có dòng này để Flutter tương tác với Native Code (Camera) trước khi runApp
  WidgetsFlutterBinding.ensureInitialized();
  
  // Lấy danh sách các camera có sẵn trên thiết bị
  try {
    cameras = await availableCameras();
    if (cameras.isEmpty) {
      debugPrint('⚠️  Cảnh báo: Không tìm thấy camera nào trên thiết bị');
    } else {
      debugPrint('✓ Tìm thấy ${cameras.length} camera(s)');
    }
  } on CameraException catch (e) {
    debugPrint('✗ Lỗi khởi tạo camera: ${e.code} - ${e.description}');
  } catch (e) {
    debugPrint('✗ Lỗi không xác định khi lấy danh sách camera: $e');
  }

  runApp(const TraiCayVNApp());
}

class TraiCayVNApp extends StatelessWidget {
  const TraiCayVNApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trái Cây VN',
      debugShowCheckedModeBanner: false, // Ẩn dải băng "DEBUG" ở góc màn hình
      theme: ThemeData(
        // Cấu hình Theme tổng thể dựa trên Design System của bạn
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.neutral,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          tertiary: AppColors.tertiary,
        ),
        useMaterial3: true, // Khuyến khích dùng Material 3 cho giao diện hiện đại
        fontFamily: 'Roboto', // Bạn có thể đổi sang 'Inter' hoặc 'Be Vietnam Pro' sau khi đã nạp font
      ),
      // Truyền camera đầu tiên (thường là camera sau) vào ScannerScreen
      home: ScannerScreen(camera: cameras.isNotEmpty ? cameras.first : null),
    );
  }
}