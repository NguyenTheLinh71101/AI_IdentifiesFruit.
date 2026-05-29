import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../result/presentation/result_screen.dart';

class AnalyzingScreen extends StatefulWidget {
  const AnalyzingScreen({Key? key}) : super(key: key);

  @override
  State<AnalyzingScreen> createState() => _AnalyzingScreenState();
}

class _AnalyzingScreenState extends State<AnalyzingScreen> {
  @override
  void initState() {
    super.initState();
    _startAnalyzing();
  }

  // Giả lập thời gian AI phân tích (3 giây) sau đó chuyển màn hình
  Future<void> _startAnalyzing() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    
    // Chuyển sang màn hình Kết Quả và không cho phép quay lại màn hình Analyzing
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const ResultScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.neutral,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Khung ảnh mô phỏng quét AI
              Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.tertiary.withOpacity(0.2),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Mock Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: Container(
                        color: AppColors.secondary.withOpacity(0.5),
                      ),
                    ),
                    // Tia quét ngang (có thể dùng AnimationController để làm nó chạy lên xuống sau này)
                    Positioned(
                      top: 120,
                      child: Container(
                        width: 250,
                        height: 2,
                        decoration: const BoxDecoration(
                          color: Colors.greenAccent,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.greenAccent,
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Badge độ chín
                    Positioned(
                      top: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Độ chín 85%',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              // Các dòng trạng thái
              const Text(
                'Đang phân tích hình dạng...',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Đang tìm kiếm vùng miền...',
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 8),
              Text(
                'Chuẩn bị dọn món!',
                style: TextStyle(color: Colors.grey[400]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}