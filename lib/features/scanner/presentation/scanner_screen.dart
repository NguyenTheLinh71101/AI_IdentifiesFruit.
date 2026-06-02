import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../core/theme/app_colors.dart';
import '../../analyzing/presentation/analyzing_screen.dart';

class ScannerScreen extends StatefulWidget {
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

  // --- Flash ---
  FlashMode _flashMode = FlashMode.off;   // mặc định tắt

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    if (widget.camera == null) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Không tìm thấy camera nào trên thiết bị');
      return;
    }

    _controller = CameraController(
      widget.camera!,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await _controller!.initialize();

      // Đặt chế độ flash mặc định (tắt)
      await _controller!.setFlashMode(_flashMode);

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

  /// Chuyển đổi giữa các chế độ flash: off → auto → always → torch → off ...
  Future<void> _toggleFlash() async {
    if (_controller == null) return;

    FlashMode nextMode;
    switch (_flashMode) {
      case FlashMode.off:
        nextMode = FlashMode.auto;
        break;
      case FlashMode.auto:
        nextMode = FlashMode.always;
        break;
      case FlashMode.always:
        nextMode = FlashMode.torch;
        break;
      case FlashMode.torch:
        nextMode = FlashMode.off;
        break;
    }

    try {
      await _controller!.setFlashMode(nextMode);
      setState(() => _flashMode = nextMode);
    } on CameraException catch (e) {
      debugPrint('Không thể đặt flash: ${e.description}');
      // Nếu chế độ không được hỗ trợ, quay về off
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không hỗ trợ chế độ flash này')),
        );
        await _controller!.setFlashMode(FlashMode.off);
        setState(() => _flashMode = FlashMode.off);
      }
    }
  }

  Future<void> _captureImage() async {
    if (!_isCameraInitialized || _controller == null || _isCapturing) return;

    try {
      setState(() => _isCapturing = true);
      final image = await _controller!.takePicture();
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AnalyzingScreen(imagePath: image.path),
        ),
      );
      setState(() => _isCapturing = false);
    } on CameraException catch (e) {
      setState(() => _isCapturing = false);
    }
  }

  Future<void> _pickImageFromGallery() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      final String imagePath = image.path.toLowerCase();
      if (imagePath.endsWith('.jpg') ||
          imagePath.endsWith('.jpeg') ||
          imagePath.endsWith('.png')) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tải ảnh thành công! Đang chuẩn bị phân tích...'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AnalyzingScreen(imagePath: image.path),
          ),
        );
      } else {
        if (!mounted) return;
        _showFormatWarning();
      }
    } catch (e) {
      debugPrint("Lỗi khi chọn ảnh: $e");
    }
  }

  void _showFormatWarning() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Định dạng không hỗ trợ',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent),
        ),
        content: const Text(
          'Hệ thống nhận diện chỉ hỗ trợ JPG, JPEG, PNG.',
          style: TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đã hiểu'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  /// Biểu tượng tương ứng với chế độ flash hiện tại
  IconData get _flashIcon {
    switch (_flashMode) {
      case FlashMode.off:
        return Icons.flash_off;
      case FlashMode.auto:
        return Icons.flash_auto;
      case FlashMode.always:
        return Icons.flash_on;
      case FlashMode.torch:
        return Icons.flashlight_on;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.neutral,
      body: Stack(
        children: [
          // Camera preview
          Positioned.fill(
            child: _errorMessage != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 64),
                        const SizedBox(height: 16),
                        Text(_errorMessage!,
                            style: const TextStyle(color: Colors.red, fontSize: 16),
                            textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            setState(() => _errorMessage = null);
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

          // Khung ngắm
          Positioned.fill(
            child: Center(
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(
                      color: AppColors.tertiary.withOpacity(0.8), width: 2),
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),

          // Các nút điều khiển
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Thư viện
                IconButton(
                  icon: const Icon(Icons.image, color: Colors.white, size: 32),
                  onPressed: _isCameraInitialized ? _pickImageFromGallery : null,
                ),
                // Nút chụp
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
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(AppColors.primary),
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.camera_alt,
                            color: AppColors.primary, size: 28),
                  ),
                ),
                // Flash
                IconButton(
                  icon: Icon(_flashIcon, color: Colors.white, size: 32),
                  onPressed: _isCameraInitialized ? _toggleFlash : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}