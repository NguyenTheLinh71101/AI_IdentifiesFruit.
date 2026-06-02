import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:excel/excel.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/nutrition.dart';

// --- Model và Database helper ---
class RecognitionRecord {
  final int? id;
  final String imagePath;
  final String fruit;
  final String region;
  final String specialty;
  final double score;
  final DateTime createdAt;

  RecognitionRecord({
    this.id,
    required this.imagePath,
    required this.fruit,
    required this.region,
    required this.specialty,
    required this.score,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'imagePath': imagePath,
    'fruit': fruit,
    'region': region,
    'specialty': specialty,
    'score': score,
    'createdAt': createdAt.toIso8601String(),
  };

  factory RecognitionRecord.fromMap(Map<String, dynamic> map) =>
      RecognitionRecord(
        id: map['id'],
        imagePath: map['imagePath'],
        fruit: map['fruit'],
        region: map['region'],
        specialty: map['specialty'],
        score: (map['score'] ?? 0.0).toDouble(),
        createdAt: DateTime.parse(map['createdAt']),
      );
}

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = await getDatabasesPath();
    return await openDatabase(
      p.join(path, 'fruit_history.db'),
      version: 2,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE recognitions(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          imagePath TEXT,
          fruit TEXT,
          region TEXT,
          specialty TEXT,
          score REAL,
          createdAt TEXT
        )
      '''),
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE recognitions ADD COLUMN score REAL');
        }
      },
    );
  }

  Future<int> insert(RecognitionRecord record) async {
    final db = await database;
    return await db.insert('recognitions', record.toMap());
  }

  Future<List<RecognitionRecord>> getAll() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'recognitions',
      orderBy: 'createdAt DESC',
    );
    return maps.map((map) => RecognitionRecord.fromMap(map)).toList();
  }

  Future<void> clearAll() async {
    final db = await database;
    await db.delete('recognitions');
  }
}

// --- Màn hình kết quả ---
class ResultScreen extends StatefulWidget {
  final String imagePath;
  final String fruit;
  final String region;
  final String specialty;
  final double score;
  final NutritionData? nutrition;

  const ResultScreen({
    Key? key,
    required this.imagePath,
    required this.fruit,
    required this.region,
    this.specialty = '',
    required this.score,
    this.nutrition,
  }) : super(key: key);

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _isExporting = false;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _saveHistory();
  }

  Future<void> _saveHistory() async {
    final record = RecognitionRecord(
      imagePath: widget.imagePath,
      fruit: widget.fruit,
      region: widget.region,
      specialty: widget.specialty,
      score: widget.score,
      createdAt: DateTime.now(),
    );
    await DatabaseHelper().insert(record);
  }

  Future<File> _generateExcelFile(List<RecognitionRecord> records) async {
    final excel = Excel.createExcel();
    final sheet = excel['Lịch sử'];

    sheet.appendRow([
      'ID',
      'Thời gian',
      'Trái cây',
      'Vùng miền',
      'Giống đặc sản',
      'Độ tin cậy',
      'Đường dẫn ảnh',
    ]);

    for (var r in records) {
      sheet.appendRow([
        r.id,
        r.createdAt.toLocal().toString(),
        r.fruit,
        r.region,
        r.specialty,
        r.score,
        r.imagePath,
      ]);
    }

    final dir = await getTemporaryDirectory();
    final fileName =
        'lich_su_nhan_dien_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    final filePath = '${dir.path}/$fileName';
    final file = File(filePath);
    await file.writeAsBytes(excel.encode()!);
    return file;
  }

  Future<void> _exportAndShare() async {
    setState(() => _isExporting = true);
    try {
      final records = await DatabaseHelper().getAll();
      if (records.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Chưa có lịch sử nào để xuất')),
          );
        }
        return;
      }
      final excelFile = await _generateExcelFile(records);
      if (mounted) {
        await Share.shareXFiles([
          XFile(excelFile.path),
        ], text: 'Lịch sử nhận diện trái cây');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi xuất file: $e')));
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _confirmAndClearHistory() async {
    final shouldDelete =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Xóa lịch sử'),
            content: const Text(
              'Bạn có chắc chắn muốn xóa toàn bộ lịch sử nhận diện? Hành động này không thể hoàn tác.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Hủy'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Xóa'),
              ),
            ],
          ),
        ) ??
        false;

    if (shouldDelete) {
      setState(() => _isDeleting = true);
      try {
        await DatabaseHelper().clearAll();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã xóa toàn bộ lịch sử')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Lỗi khi xóa lịch sử: $e')));
        }
      } finally {
        if (mounted) setState(() => _isDeleting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.neutral,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              height: 300,
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
                image: DecorationImage(
                  image: FileImage(File(widget.imagePath)),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Thẻ thông tin trái cây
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
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.region,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  if (widget.specialty.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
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
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.verified,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Độ tin cậy: ${(widget.score * 100).toInt()}%',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Hiển thị dinh dưỡng hoặc thông báo nếu không có dữ liệu
            if (widget.nutrition != null)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thành phần dinh dưỡng (trên 100g)',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 250,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: _getMaxNutritionValue(widget.nutrition!),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  const labels = [
                                    'Calo',
                                    'Chất béo',
                                    'Đường',
                                    'Carbs',
                                    'Đạm',
                                  ];
                                  if (value.toInt() >= 0 &&
                                      value.toInt() < labels.length) {
                                    return Text(
                                      labels[value.toInt()],
                                      style: const TextStyle(fontSize: 12),
                                    );
                                  }
                                  return const Text('');
                                },
                                reservedSize: 30,
                              ),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups: [
                            BarChartGroupData(
                              x: 0,
                              barRods: [
                                BarChartRodData(
                                  toY: widget.nutrition!.calories,
                                  width: 20,
                                  color: Colors.orange,
                                ),
                              ],
                            ),
                            BarChartGroupData(
                              x: 1,
                              barRods: [
                                BarChartRodData(
                                  toY: widget.nutrition!.fat,
                                  width: 20,
                                  color: Colors.blue,
                                ),
                              ],
                            ),
                            BarChartGroupData(
                              x: 2,
                              barRods: [
                                BarChartRodData(
                                  toY: widget.nutrition!.sugar,
                                  width: 20,
                                  color: Colors.red,
                                ),
                              ],
                            ),
                            BarChartGroupData(
                              x: 3,
                              barRods: [
                                BarChartRodData(
                                  toY: widget.nutrition!.carbs,
                                  width: 20,
                                  color: Colors.green,
                                ),
                              ],
                            ),
                            BarChartGroupData(
                              x: 4,
                              barRods: [
                                BarChartRodData(
                                  toY: widget.nutrition!.protein,
                                  width: 20,
                                  color: Colors.purple,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Đơn vị: kcal (calo), gram (các chất còn lại)',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              )
            else
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: Text(
                    'Không tìm thấy thông tin về dinh dưỡng',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ),
              ),

            const SizedBox(height: 20),

            // Nút xuất Excel
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: _isExporting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download),
                  label: Text(
                    _isExporting ? 'Đang xuất...' : 'Xuất lịch sử Excel',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _isExporting ? null : _exportAndShare,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Nút xóa lịch sử
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: _isDeleting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.delete_forever),
                  label: Text(
                    _isDeleting ? 'Đang xóa...' : 'Xóa toàn bộ lịch sử',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: (_isDeleting || _isExporting)
                      ? null
                      : _confirmAndClearHistory,
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  double _getMaxNutritionValue(NutritionData data) {
    final values = [
      data.calories,
      data.fat,
      data.sugar,
      data.carbs,
      data.protein,
    ];
    final max = values.reduce((a, b) => a > b ? a : b);
    return (max * 1.2).ceilToDouble();
  }
}
