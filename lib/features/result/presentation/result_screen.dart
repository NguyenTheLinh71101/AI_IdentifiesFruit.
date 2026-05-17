import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.neutral,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. Header Image
            Stack(
              children: [
                Container(
                  height: 300,
                  decoration: const BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.white.withOpacity(0.8),
                          child: const Icon(Icons.arrow_back, color: AppColors.textDark),
                        ),
                        CircleAvatar(
                          backgroundColor: Colors.white.withOpacity(0.8),
                          child: const Icon(Icons.share, color: AppColors.textDark),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            
            // 2. Nội dung chi tiết
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Thẻ Tiêu đề
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Xoài', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                            Text('Mangifera indica', style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.2), borderRadius: BorderRadius.circular(16)),
                          child: const Text('Độ tin cậy: 98%', style: TextStyle(color: AppColors.secondary, fontWeight: FontWeight.bold)),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Thẻ Đặc sản Vùng miền
                  _buildInfoCard(
                    title: 'Đặc sản Vùng miền',
                    icon: Icons.map_outlined,
                    bgColor: Colors.white,
                    content: const Column(
                      children: [
                        ListTile(leading: Icon(Icons.location_on, color: AppColors.primary), title: Text('Xoài Cát Hòa Lộc'), subtitle: Text('Cái Bè, Tiền Giang')),
                        ListTile(leading: Icon(Icons.location_on, color: AppColors.primary), title: Text('Xoài Tượng Da Xanh'), subtitle: Text('Đồng bằng Sông Cửu Long')),
                      ],
                    )
                  ),
                  const SizedBox(height: 16),

                  // Thẻ Tri thức Địa lý - Văn hóa
                  _buildInfoCard(
                    title: 'Tri thức Địa lý - Văn hóa',
                    icon: Icons.menu_book,
                    bgColor: AppColors.primary,
                    textColor: Colors.white,
                    content: const Text(
                      'Được nuôi dưỡng bởi lượng phù sa màu mỡ và khí hậu nhiệt đới gió mùa...',
                      style: TextStyle(color: Colors.white, height: 1.5),
                    )
                  ),
                  const SizedBox(height: 16),

                  // Thẻ Hướng dẫn viên ẩm thực
                  _buildInfoCard(
                    title: 'Hướng dẫn viên ẩm thực',
                    icon: Icons.restaurant,
                    bgColor: AppColors.tertiary,
                    textColor: AppColors.textDark,
                    content: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.5), borderRadius: BorderRadius.circular(16)),
                      child: const Text('Mẹo chọn xoài ngon\nChọn quả có da căng bóng, đều màu...'),
                    )
                  ),
                ],
              ),
            )
          ],
        ),
      ),
      // 3. Bottom Action Bar (Nghe thuyết minh & Mua đặc sản)
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                flex: 1,
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.volume_up, color: AppColors.primary),
                  label: const Text('Nghe thuyết minh', style: TextStyle(color: AppColors.primary, fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 1,
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.shopping_bag),
                  label: const Text('Mua đặc sản này', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({required String title, required IconData icon, required Color bgColor, Color textColor = AppColors.textDark, required Widget content}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: textColor),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          content,
        ],
      ),
    );
  }
}