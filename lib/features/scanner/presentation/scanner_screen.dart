import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart'; // Bổ sung thư viện chọn ảnh
import 'dart:io';
import '../../../core/theme/app_colors.dart';
import '../../analyzing/presentation/analyzing_screen.dart';

class ScannerScreen extends StatefulWidget {
  // 1. Khai báo biến camera ở đây để nhận dữ liệu từ main.dart
  final CameraDescription? camera;
  
  const ScannerScreen({super.key, this.camera});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  CameraController? _controller;
  bool _isCameraInitialized = false;
  String? _errorMessage;
  bool _isCapturing = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  // 2. Hàm khởi tạo luồng camera với xử lý lỗi tốt hơn
  Future<void> _initializeCamera() async {
    if (widget.camera == null) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Không tìm thấy camera nào trên thiết bị';
      });
      return;
    }

    _controller = CameraController(
      widget.camera!,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await _controller!.initialize();
      
      // Bắt lỗi khi camera không khả dụng
      if (!mounted) return;
      
      setState(() {
        _isCameraInitialized = true;
        _errorMessage = null;
      });
      
      debugPrint('✓ Camera đã khởi tạo thành công');
    } on CameraException catch (e) {
      debugPrint('✗ Lỗi camera: ${e.code} - ${e.description}');
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Lỗi khởi tạo camera: ${e.code}';
        _isCameraInitialized = false;
      });
    } catch (e) {
      debugPrint('✗ Lỗi không xác định: $e');
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Lỗi không xác định: $e';
        _isCameraInitialized = false;
      });
    }
  }

  // 3. Hàm chụp ảnh từ camera
  Future<void> _captureImage() async {
    if (!_isCameraInitialized || _controller == null || _isCapturing) {
      return;
    }

    try {
      setState(() {
        _isCapturing = true;
      });

      final image = await _controller!.takePicture();
      
      debugPrint('✓ Ảnh đã chụp: ${image.path}');
      
      // Hiển thị thông báo thành công
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ảnh đã chụp: ${File(image.path).path}'),
          duration: const Duration(seconds: 2),
        ),
      );
      
      setState(() {
        _isCapturing = false;
      });
      
      // TODO: Xử lý ảnh đã chụp (gửi đến model AI, lưu vào database, etc.)
    } on CameraException catch (e) {
      debugPrint('✗ Lỗi chụp ảnh: ${e.code} - ${e.description}');
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi chụp ảnh: ${e.code}'),
          backgroundColor: Colors.red,
        ),
      );
      
      setState(() {
        _isCapturing = false;
      });
    }
  }

  // 4. Hàm xử lý chọn ảnh từ thư viện và kiểm tra định dạng
  Future<void> _pickImageFromGallery() async {
    final ImagePicker picker = ImagePicker();

    try {
      // Mở thư viện ảnh
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);

      if (image != null) {
        // Lấy đường dẫn file và chuyển về chữ thường để kiểm tra đuôi
        final String imagePath = image.path.toLowerCase();

        // Kiểm tra định dạng tiêu chuẩn
        if (imagePath.endsWith('.jpg') ||
            imagePath.endsWith('.jpeg') ||
            imagePath.endsWith('.png')) {

          // Định dạng hợp lệ
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tải ảnh thành công! Đang chuẩn bị phân tích...'),
              backgroundColor: Colors.green,
            ),
          );
          
          Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const AnalyzingScreen()),
                        );

        } else {
          // Định dạng không hợp lệ: Hiện thông báo nhắc nhở
          if (!mounted) return;
          _showFormatWarning();
        }
      }
    } catch (e) {
      debugPrint("Lỗi khi chọn ảnh: $e");
    }
  }

  // 5. Hàm hiển thị hộp thoại cảnh báo định dạng
  void _showFormatWarning() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Định dạng không hỗ trợ',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent),
          ),
          content: const Text(
            'Hệ thống nhận diện chỉ hỗ trợ các định dạng hình ảnh tiêu chuẩn như:\n\n• JPG\n• JPEG\n• PNG\n\nVui lòng chọn lại ảnh có định dạng phù hợp.',
            style: TextStyle(height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(), // Đóng hộp thoại
              child: const Text('Đã hiểu', style: TextStyle(fontSize: 16)),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.neutral,
      appBar: AppBar(
        backgroundColor: AppColors.neutral,
        elevation: 0,
        leading: const Icon(Icons.menu, color: AppColors.primary),
        title: const Text(
          'Trái Cây VN',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            fontStyle: FontStyle.italic,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle_outlined, color: AppColors.primary),
            onPressed: () {},
          )
        ],
      ),
      body: Stack(
        children: [
          // LỚP NỀN: Hiển thị camera thực tế
          Positioned.fill(
            child: _errorMessage != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 64),
                        const SizedBox(height: 16),
                        Text(
                          _errorMessage!,
                          style: const TextStyle(color: Colors.red, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _errorMessage = null;
                            });
                            _initializeCamera();
                          },
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  )
                : _isCameraInitialized
                    ? CameraPreview(_controller!)
                    : const Center(
                        child: CircularProgressIndicator(color: AppColors.primary),
                      ),
          ),
          
          // KHUNG NGẮM: Viewfinder ở giữa
          Positioned.fill(
            child: Center(
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.tertiary.withOpacity(0.8), 
                    width: 2
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),

          // CỤM NÚT CHỤP ẢNH
          Positioned(
            bottom: 30, 
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: const Icon(Icons.image, color: Colors.white, size: 32),
                  // Đã gắn hàm gọi Gallery vào đây
                  onPressed: _isCameraInitialized ? _pickImageFromGallery : null,
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: FloatingActionButton(
                    backgroundColor: Colors.white,
                    elevation: 0,
                    onPressed: _isCameraInitialized && !_isCapturing 
                        ? _captureImage 
                        : null,
                    child: _isCapturing
                        ? const SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.camera_alt, color: AppColors.primary, size: 28),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.flash_off, color: Colors.white, size: 32),
                  onPressed: _isCameraInitialized ? () {
                    // TODO: Điều chỉnh flash mode
                  } : null,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColors.neutral,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.camera_rounded), label: 'Scanner'),
          BottomNavigationBarItem(icon: Icon(Icons.map_outlined), label: 'Explore'),
        ],
      ),
    );
  }
}