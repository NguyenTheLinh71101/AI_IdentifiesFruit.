import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/theme/app_colors.dart';
import '../../../models/nutrition.dart';          // 👈 import shared model
import '../../result/presentation/result_screen.dart';

class AnalyzingScreen extends StatefulWidget {
  final String imagePath;
  const AnalyzingScreen({Key? key, required this.imagePath}) : super(key: key);

  @override
  State<AnalyzingScreen> createState() => _AnalyzingScreenState();
}

class _AnalyzingScreenState extends State<AnalyzingScreen> {
  final String _webhookUrl =
      'https://phuongkhuu.app.n8n.cloud/webhook/fruit-recognition';

  @override
  void initState() {
    super.initState();
    _startAnalyzing();
  }

  Future<void> _startAnalyzing() async {
    try {
      final File imageFile = File(widget.imagePath);
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      final response = await http.post(
        Uri.parse(_webhookUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'image': base64Image}),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final String fruit = jsonData['fruit'] ?? 'Không xác định';
        final String answer = jsonData['answer'] ?? 'Không có thông tin';
        final String specialty = jsonData['specialty'] ?? '';
        final double score = (jsonData['score'] ?? 0.0).toDouble();

        // Parse nutrition using the shared model
        NutritionData? nutrition;
        final nutritionMap = jsonData['nutrition'];
        if (nutritionMap != null && nutritionMap is Map<String, dynamic>) {
          nutrition = NutritionData.fromMap(nutritionMap);
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(
              imagePath: widget.imagePath,
              fruit: fruit,
              region: answer,
              specialty: specialty,
              score: score,
              nutrition: nutrition,
            ),
          ),
        );
      } else {
        _showError('Lỗi kết nối máy chủ (${response.statusCode})');
      }
    } catch (e) {
      _showError('Đã xảy ra lỗi: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
    Navigator.pop(context);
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
              Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  image: DecorationImage(
                    image: FileImage(File(widget.imagePath)),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'Đang phân tích...',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}