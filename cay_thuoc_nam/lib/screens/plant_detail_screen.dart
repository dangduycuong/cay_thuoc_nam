import 'package:cay_thuoc_nam/screens/image_viewer_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../models/plant_model.dart';
import '../services/bookmark_service.dart';
import '../services/font_size_service.dart';

class PlantDetailScreen extends StatelessWidget {
  final Plant plant;

  const PlantDetailScreen({super.key, required this.plant});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: FontSizeService.fontScale,
      builder: (context, scale, _) {
        return Scaffold(
          backgroundColor: Colors.grey.shade100,
          appBar: AppBar(
            title: Text(plant.name),
            actions: [
              // Cụm điều chỉnh cỡ chữ: A- 100% A+
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(20),
                      ),
                      onTap: FontSizeService.decrease,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Text(
                          'A-',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: FontSizeService
                          .reset, // Chạm vào số % để đưa nhanh về 100%
                      child: Text(
                        '${(scale * 100).round()}%',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: Colors.green.shade900,
                        ),
                      ),
                    ),
                    InkWell(
                      borderRadius: const BorderRadius.horizontal(
                        right: Radius.circular(20),
                      ),
                      onTap: FontSizeService.increase,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Text(
                          'A+',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Nút lưu yêu thích (Bookmark)
              ValueListenableBuilder<List<String>>(
                valueListenable: BookmarkService.bookmarkedIds,
                builder: (context, ids, _) {
                  final isSaved = ids.contains(plant.id);
                  return IconButton(
                    tooltip: isSaved ? 'Bỏ lưu' : 'Lưu cây thuốc',
                    icon: Icon(
                      isSaved ? Icons.favorite : Icons.favorite_border,
                      color: isSaved ? Colors.red : null,
                    ),
                    onPressed: () => BookmarkService.toggleBookmark(plant.id),
                  );
                },
              ),
            ],
          ),

          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Ảnh minh họa cây thuốc (hiển thị trọn vẹn tỉ lệ gốc + bấm để zoom)
                if (plant.imageUrl.isNotEmpty)
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ImageViewerScreen(
                          imageUrl: plant.imageUrl,
                          title: plant.name,
                        ),
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: double.infinity,
                            constraints: const BoxConstraints(maxHeight: 350),
                            color: Colors.white,
                            child: CachedNetworkImage(
                              imageUrl: plant.imageUrl,
                              httpHeaders: const {
                                'User-Agent':
                                    'CayThuocNamApp/1.0 (Flutter Mobile App)',
                              },
                              width: double.infinity,
                              fit: BoxFit.contain,
                              placeholder: (context, url) => const SizedBox(
                                height: 220,
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                              errorWidget: (context, url, error) =>
                                  _buildPlaceholder(),
                            ),
                          ),
                        ),
                        // Nút gợi ý phóng to góc dưới bên phải ảnh
                        Container(
                          margin: const EdgeInsets.all(10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.zoom_in,
                                color: Colors.white,
                                size: 16,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Phóng to',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  _buildPlaceholder(),

                const SizedBox(height: 16),

                // 2. Thẻ thông tin định danh thực vật
                _buildInfoCard(
                  scale: scale,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (plant.isEssential70)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '70 Cây Thuốc Tiêu Biểu - Bộ Y Tế',
                            style: TextStyle(
                              fontSize: 12 * scale,
                              fontWeight: FontWeight.w600,
                              color: Colors.green.shade900,
                            ),
                          ),
                        ),
                      Text(
                        plant.name,
                        style: TextStyle(
                          fontSize: 24 * scale,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade900,
                        ),
                      ),
                      if (plant.scientificName.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          plant.scientificName,
                          style: TextStyle(
                            fontSize: 16 * scale,
                            fontStyle: FontStyle.italic,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                      const Divider(height: 24),
                      _buildMetaRow(
                        Icons.label_outline,
                        'Tên gọi khác',
                        plant.otherNames.join(', '),
                        scale,
                      ),
                      _buildMetaRow(
                        Icons.account_tree_outlined,
                        'Họ thực vật',
                        plant.family,
                        scale,
                      ),
                      _buildMetaRow(
                        Icons.spa_outlined,
                        'Bộ phận dùng',
                        plant.partUsed,
                        scale,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 3. Thẻ thông tin Dược lý & Công dụng
                _buildInfoCard(
                  scale: scale,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailBlock(
                        icon: Icons.balance,
                        title: 'Tính vị, quy kinh',
                        content: plant.propertiesMeridians,
                        scale: scale,
                      ),
                      _buildDetailBlock(
                        icon: Icons.healing,
                        title: 'Công năng, chủ trị',
                        content: plant.functionsIndications,
                        scale: scale,
                      ),
                      _buildDetailBlock(
                        icon: Icons.medication_liquid,
                        title: 'Cách dùng, liều lượng',
                        content: plant.dosage,
                        scale: scale,
                      ),
                      _buildDetailBlock(
                        icon: Icons.warning_amber_rounded,
                        title: 'Kiêng kỵ & Lưu ý sử dụng',
                        content: plant.contraindications,
                        scale: scale,
                        isWarning: true,
                        isLast: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 4. Hộp Miễn trừ trách nhiệm y tế chuẩn (Medical Disclaimer)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber.shade300),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.health_and_safety,
                        color: Colors.amber.shade900,
                        size: 26,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Miễn trừ trách nhiệm y tế',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14 * scale,
                                color: Colors.amber.shade900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Thông tin dược liệu được tổng hợp từ tài liệu của Bộ Y tế và Dược điển Việt Nam, chỉ mang tính chất tham khảo và tra cứu học thuật. Không tự ý sử dụng để thay thế cho việc chẩn đoán hoặc điều trị y khoa. Vui lòng tham khảo ý kiến bác sĩ hoặc thầy thuốc Y học cổ truyền trước khi dùng.',
                              style: TextStyle(
                                fontSize: 13 * scale,
                                height: 1.45,
                                color: Colors.grey.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoCard({required Widget child, required double scale}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildMetaRow(
    IconData icon,
    String label,
    String value,
    double scale,
  ) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.green.shade700),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 14.5 * scale,
                  color: Colors.black87,
                  height: 1.4,
                ),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailBlock({
    required IconData icon,
    required String title,
    required String content,
    required double scale,
    bool isWarning = false,
    bool isLast = false,
  }) {
    if (content.trim().isEmpty) return const SizedBox.shrink();
    final color = isWarning ? Colors.red.shade700 : Colors.green.shade800;
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16 * scale,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: TextStyle(
              fontSize: 15 * scale,
              height: 1.5,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      height: 180,
      width: double.infinity,
      color: Colors.green.shade50,
      child: const Icon(Icons.local_florist, size: 70, color: Colors.green),
    );
  }
}
