import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _openExternalUrl(BuildContext context, String urlString) async {
    final uri = Uri.parse(urlString);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không thể mở liên kết trên thiết bị này.'),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xảy ra lỗi khi mở trình duyệt.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tách chuỗi URL để đảm bảo an toàn khi copy code
    final mohDocUrl =
        'https://datafiles'
        '.chinhphu.vn/cpp/files/vbpq/2013/12/tt-40.pdf';
    final duocDienUrl =
        'https://duocdienvietnam'
        '.com/duoc-lieu/';
    final vienDuocLieuUrl =
        'https://vienduoclieu'
        '.org.vn/';
    final wikimediaUrl =
        'https://commons'
        '.wikimedia.org/';

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(title: const Text('Giới thiệu & Tài liệu tham khảo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Thẻ thông tin ứng dụng
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.green.shade100,
                    child: Icon(
                      Icons.eco,
                      size: 42,
                      color: Colors.green.shade800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tra Cứu Cây Thuốc Nam',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Phiên bản 1.0.0',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Ứng dụng hỗ trợ tra cứu nhanh đặc điểm thực vật, tính vị quy kinh, công năng chủ trị và lưu ý sử dụng của các vị thuốc Nam phổ biến tại Việt Nam.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14.5, height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. Thẻ Nguồn tài liệu tham khảo học thuật (Có link bấm mở trực tiếp)
            _buildSectionCard(
              title: 'Nguồn tài liệu tham khảo chính thống',
              icon: Icons.menu_book_rounded,
              children: [
                _buildReferenceItem(
                  context: context,
                  title: '1. Bộ Y tế Việt Nam (Thông tư 40/2013/TT-BYT & QĐ 4664/QĐ-BYT)',
                  desc: 'Danh mục 70 cây thuốc Nam thiết yếu sử dụng trong các cơ sở khám bệnh, chữa bệnh bằng Y học cổ truyền.',
                  linkLabel: 'Xem văn bản gốc trên Cổng TTĐT Chính phủ',
                  url: mohDocUrl,
                ),
                _buildReferenceItem(
                  context: context,
                  title: '2. Dược điển Việt Nam V (Bộ Y tế ban hành)',
                  desc: 'Hệ thống quy chuẩn quốc gia về tính vị quy kinh, công năng chủ trị, liều dùng và kiêng kỵ của dược liệu.',
                  linkLabel: 'Tra cứu chuyên luận Dược điển trực tuyến',
                  url: duocDienUrl,
                ),
                _buildReferenceItem(
                  context: context,
                  title: '3. Viện Dược liệu – Bộ Y tế (NIMM)',
                  desc: 'Cơ quan nghiên cứu đầu ngành cấp quốc gia về kiểm định loài và tài nguyên cây thuốc Việt Nam.',
                  linkLabel: 'Truy cập Cổng thông tin Viện Dược liệu',
                  url: vienDuocLieuUrl,
                ),
                _buildReferenceItem(
                  context: context,
                  title: '4. Cơ sở dữ liệu mở Wikimedia Commons',
                  desc: 'Nguồn tư liệu hình ảnh thực vật học minh họa đặc điểm nhận diện của các loài cây thuốc.',
                  linkLabel: 'Truy cập kho tư liệu Wikimedia Commons',
                  url: wikimediaUrl,
                  isLast: true,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 3. Thẻ Khuyến cáo & Miễn trừ trách nhiệm y tế
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.amber.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.health_and_safety,
                        color: Colors.amber.shade900,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Khuyến cáo & Miễn trừ trách nhiệm',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.amber.shade900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• Toàn bộ thông tin trong ứng dụng chỉ phục vụ mục đích tra cứu, học tập và tham khảo kiến thức Y học cổ truyền.\n'
                    '• Nội dung này không thay thế cho lời khuyên, chẩn đoán hoặc phác đồ điều trị của bác sĩ chuyên khoa.\n'
                    '• Người dùng không tự ý thu hái, bào chế hoặc sử dụng dược liệu khi chưa có sự thăm khám và hướng dẫn của thầy thuốc có chuyên môn.',
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.5,
                      color: Colors.grey.shade800,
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
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.green.shade800),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade900,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _buildReferenceItem({
    required BuildContext context,
    required String title,
    required String desc,
    required String linkLabel,
    required String url,
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            style: TextStyle(
              fontSize: 13.5,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: () => _openExternalUrl(context, url),
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.open_in_new,
                    size: 15,
                    color: Colors.green.shade700,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      linkLabel,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.green.shade700,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
