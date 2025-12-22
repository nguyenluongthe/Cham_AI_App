import 'package:flutter/material.dart';

enum KnowledgeType {
  history,
  writing,
  classification,
}

class KnowledgeDetailScreen extends StatelessWidget {
  final KnowledgeType type;

  const KnowledgeDetailScreen({
    super.key,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle()),
        backgroundColor: const Color(0xFF8B1538),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _getContent(),
        ),
      ),
    );
  }

  String _getTitle() {
    switch (type) {
      case KnowledgeType.history:
        return 'Lịch sử vương quốc Champa';
      case KnowledgeType.writing:
        return 'Ý nghĩa hệ chữ';
      case KnowledgeType.classification:
        return 'Phân loại hình học chữ';
    }
  }

  List<Widget> _getContent() {
    switch (type) {
      case KnowledgeType.history:
        return _historyContent();
      case KnowledgeType.writing:
        return _writingContent();
      case KnowledgeType.classification:
        return _classificationContent();
    }
  }

  List<Widget> _historyContent() {
    return [
      _SectionTitle(icon: Icons.history, title: 'Tổng quan'),
      _ContentCard(
        content: '''Vương quốc Champa là một nền văn minh Ấn Độ hóa cổ đại tồn tại từ khoảng thế kỷ 2 đến thế kỷ 19 tại khu vực miền Trung Việt Nam ngày nay.

Champa được biết đến với:
• Kiến trúc đền tháp độc đáo
• Hệ thống chữ viết Champa dựa trên chữ Brahmi
• Nghệ thuật điêu khắc tinh xảo
• Thương mại hàng hải phát triển''',
      ),
      const SizedBox(height: 24),
      _SectionTitle(icon: Icons.calendar_today, title: 'Các triều đại chính'),
      _TimelineItem(
        period: 'Thế kỷ 2-8',
        title: 'Thời kỳ đầu',
        description: 'Thành lập vương quốc, phát triển văn tự và kiến trúc',
      ),
      _TimelineItem(
        period: 'Thế kỷ 9-10',
        title: 'Thời kỳ hưng thịnh',
        description: 'Mở rộng lãnh thổ, phát triển thương mại với Ấn Độ và Trung Quốc',
      ),
      _TimelineItem(
        period: 'Thế kỷ 11-15',
        title: 'Thời kỳ suy thoái',
        description: 'Xung đột với Đại Việt, mất dần lãnh thổ',
      ),
      _TimelineItem(
        period: 'Thế kỷ 17-19',
        title: 'Thời kỳ cuối',
        description: 'Sáp nhập vào Việt Nam',
      ),
      const SizedBox(height: 24),
      _SectionTitle(icon: Icons.person, title: 'Vua chúa nổi tiếng'),
      _RulerCard(
        name: 'Bhadravarman I',
        reign: 'Thế kỷ 4',
        achievement: 'Xây dựng đền tháp Mỹ Sơn đầu tiên',
      ),
      _RulerCard(
        name: 'Harivarman I',
        reign: '787-803',
        achievement: 'Thống nhất các tiểu quốc Champa',
      ),
      _RulerCard(
        name: 'Indravarman II',
        reign: '854-893',
        achievement: 'Thời kỳ hoàng kim của kiến trúc',
      ),
    ];
  }

  List<Widget> _writingContent() {
    return [
      _SectionTitle(icon: Icons.article, title: 'Nguồn gốc'),
      _ContentCard(
        content: '''Chữ Champa phát triển từ chữ Brahmi của Ấn Độ, được du nhập vào khu vực Đông Nam Á từ thế kỷ 2-3.

Hệ thống chữ Champa:
• Chữ cái: Gồm nguyên âm và phụ âm
• Dấu phụ: Thay đổi cách phát âm
• Viết từ trái sang phải
• Không có dấu cách giữa các từ''',
      ),
      const SizedBox(height: 24),
      _SectionTitle(icon: Icons.keyboard, title: 'Cấu trúc chữ'),
      _CharacterStructureCard(
        type: 'Nguyên âm (Vowels)',
        examples: ['a', 'i', 'u', 'e', 'o'],
        description: 'Nguyên âm cơ bản, có thể đứng độc lập',
      ),
      _CharacterStructureCard(
        type: 'Phụ âm (Consonants)',
        examples: ['k', 'c', 't', 'p', 'm', 'y', 'r', 'l', 'v', 's', 'h'],
        description: 'Phụ âm kết hợp với nguyên âm tạo thành âm tiết',
      ),
      _CharacterStructureCard(
        type: 'Dấu phụ (Diacritics)',
        examples: ['ā', 'ī', 'ū', 'ṃ', 'ḥ'],
        description: 'Thay đổi cách phát âm của chữ cái cơ bản',
      ),
      const SizedBox(height: 24),
      _SectionTitle(icon: Icons.translate, title: 'Cách đọc'),
      _ContentCard(
        content: '''Latin transcription là cách ghi âm chữ Champa bằng chữ Latinh để dễ đọc:

Ví dụ:
• po ku → Vua (phát âm: po ku)
• yāṅ → Ngài, đấng (phát âm: yang)
• śrī → Thịnh vượng (phát âm: sri)
• vijaya → Chiến thắng (phát âm: vi-ja-ya)

Dấu đặc biệt:
• ā, ī, ū: Nguyên âm dài
• ṃ, ḥ: Phụ âm đặc biệt
• ś, ṣ: Các biến thể của 's' ''',
      ),
    ];
  }

  List<Widget> _classificationContent() {
    return [
      _SectionTitle(icon: Icons.grid_view, title: 'Phân loại theo nhóm âm'),
      _ContentCard(
        content: '''Chữ Champa được phân loại theo cách phát âm và vị trí trong hệ thống ngữ âm:''',
      ),
      const SizedBox(height: 16),
      _ClassificationCard(
        category: 'Nhóm âm mũi (Gutturals)',
        letters: ['k', 'kh', 'g', 'gh', 'ṅ'],
        description: 'Phát âm từ cổ họng',
        color: const Color(0xFF1976D2),
      ),
      _ClassificationCard(
        category: 'Nhóm âm ngạc (Palatals)',
        letters: ['c', 'ch', 'j', 'jh', 'ñ'],
        description: 'Phát âm từ vòm miệng',
        color: const Color(0xFF388E3C),
      ),
      _ClassificationCard(
        category: 'Nhóm âm cuốn lưỡi (Cerebrals)',
        letters: ['ṭ', 'ṭh', 'ḍ', 'ḍh', 'ṇ'],
        description: 'Lưỡi cuộn lại khi phát âm',
        color: const Color(0xFFF57C00),
      ),
      _ClassificationCard(
        category: 'Nhóm âm răng (Dentals)',
        letters: ['t', 'th', 'd', 'dh', 'n'],
        description: 'Lưỡi chạm vào răng',
        color: const Color(0xFFE91E63),
      ),
      _ClassificationCard(
        category: 'Nhóm âm môi (Labials)',
        letters: ['p', 'ph', 'b', 'bh', 'm'],
        description: 'Phát âm bằng môi',
        color: const Color(0xFF9C27B0),
      ),
      const SizedBox(height: 24),
      _SectionTitle(icon: Icons.auto_awesome, title: 'Các ký tự đặc biệt'),
      _SpecialCharacterCard(
        char: 'anusvāra (ṃ)',
        description: 'Âm mũi sau nguyên âm',
        example: 'saṃ → sam',
      ),
      _SpecialCharacterCard(
        char: 'visarga (ḥ)',
        description: 'Âm thở nhẹ',
        example: 'punaḥ → punah',
      ),
      _SpecialCharacterCard(
        char: 'virama',
        description: 'Dấu loại bỏ nguyên âm',
        example: 'Biến k thành k·',
      ),
    ];
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF8B1538)),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF8B1538),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContentCard extends StatelessWidget {
  final String content;

  const _ContentCard({required this.content});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          content,
          style: const TextStyle(fontSize: 15, height: 1.6),
        ),
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final String period;
  final String title;
  final String description;

  const _TimelineItem({
    required this.period,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: Color(0xFF8B1538),
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 2,
                height: 60,
                color: const Color(0xFFD4A574),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  period,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RulerCard extends StatelessWidget {
  final String name;
  final String reign;
  final String achievement;

  const _RulerCard({
    required this.name,
    required this.reign,
    required this.achievement,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFD4A574),
          child: Icon(Icons.person, color: Colors.white),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('$reign\n$achievement'),
        isThreeLine: true,
      ),
    );
  }
}

class _CharacterStructureCard extends StatelessWidget {
  final String type;
  final List<String> examples;
  final String description;

  const _CharacterStructureCard({
    required this.type,
    required this.examples,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              type,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF8B1538),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: examples.map((e) => Chip(
                label: Text(e, style: const TextStyle(fontFamily: 'monospace', fontSize: 16)),
                backgroundColor: const Color(0xFFD4A574).withOpacity(0.2),
              )).toList(),
            ),
            const SizedBox(height: 8),
            Text(description, style: TextStyle(color: Colors.grey[700])),
          ],
        ),
      ),
    );
  }
}

class _ClassificationCard extends StatelessWidget {
  final String category;
  final List<String> letters;
  final String description;
  final Color color;

  const _ClassificationCard({
    required this.category,
    required this.letters,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    category,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: letters.map((letter) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Text(
                  letter,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 18,
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )).toList(),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecialCharacterCard extends StatelessWidget {
  final String char;
  final String description;
  final String example;

  const _SpecialCharacterCard({
    required this.char,
    required this.description,
    required this.example,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF8B1538).withOpacity(0.1),
          child: const Icon(Icons.stars, color: Color(0xFF8B1538)),
        ),
        title: Text(
          char,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('$description\nVí dụ: $example'),
        isThreeLine: true,
      ),
    );
  }
}
