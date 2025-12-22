import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Giới thiệu'),
        backgroundColor: Colors.orange.shade700,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Icon(Icons.article, size: 100, color: Colors.orange.shade700),
                  const SizedBox(height: 16),
                  const Text(
                    'Dịch thuật Chữ Chăm',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Phiên bản 1.0.0',
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            _buildSection(
              'Về ứng dụng',
              'Ứng dụng Dịch thuật Chữ Chăm là công cụ hỗ trợ nghiên cứu và bảo tồn văn hóa Chăm. '
                  'Ứng dụng cung cấp thông tin chi tiết về các bia đá Chăm cổ, bao gồm hình ảnh, '
                  'văn bản La-tinh và bản dịch tiếng Anh.',
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Nguồn dữ liệu',
              'Dữ liệu trong ứng dụng được tổng hợp từ các nghiên cứu khoa học về văn hóa Chăm, '
                  'bao gồm các công trình tại Mỹ Sơn và các di tích lịch sử khác tại Việt Nam.',
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Tính năng',
              '• Xem danh sách các bia đá Chăm\n'
                  '• Tìm kiếm theo tên, địa điểm\n'
                  '• Xem chi tiết thông tin từng bia\n'
                  '• Lưu trữ yêu thích\n'
                  '• Chia sẻ thông tin',
            ),
            const SizedBox(height: 40),
            const Divider(),
            const SizedBox(height: 20),
            Center(
              child: Column(
                children: [
                  Text(
                    'Phát triển bởi AI for Life',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '© 2025 - Bảo tồn văn hóa Chăm',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          content,
          style: TextStyle(
            fontSize: 15,
            height: 1.6,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }
}
