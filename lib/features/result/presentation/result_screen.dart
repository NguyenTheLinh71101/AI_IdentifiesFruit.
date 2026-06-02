import 'dart:io';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/app_colors.dart';

class ResultScreen extends StatefulWidget {
  final String imagePath;
  final String fruit;
  final String region;
  final String specialty;

  const ResultScreen({
    Key? key,
    required this.imagePath,
    required this.fruit,
    required this.region,
    this.specialty = '',
  }) : super(key: key);

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _isDownloading = false;

  Future<void> _downloadExcel() async {
    setState(() => _isDownloading = true);
    try {
      const String sheetId = '1RA29uKpWEb1R6eqcgm6bf_NedKMWr2ugBSKTzO8YDe0';
      final String exportUrl =
          'https://docs.google.com/spreadsheets/d/$sheetId/export?format=xlsx';

      final dio = Dio();
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/lich_su_nhan_dien.xlsx';

      // Tải file Excel
      await dio.download(exportUrl, filePath);

      if (mounted) {
        // Mở bảng Share để người dùng lưu file vào máy
        await Share.shareXFiles(
          [XFile(filePath)],
          text: 'Lịch sử nhận diện trái cây',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi tải file: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.neutral,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header ảnh
            Container(
              height: 300,
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(32)),
                image: DecorationImage(
                  image: FileImage(File(widget.imagePath)),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Thẻ kết quả chính
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.fruit,
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  // Vùng miền (region) trước
                  Text(
                    widget.region,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  // Giống đặc sản (specialty) sau
                  if (widget.specialty.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.specialty,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Nút tải Excel
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: _isDownloading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.download),
                  label:
                      Text(_isDownloading ? 'Đang tải...' : 'Tải lịch sử Excel'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _isDownloading ? null : _downloadExcel,
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}