import 'package:flutter/material.dart';
import '../models/dictionary_entry_model.dart';
import '../services/dictionary_service.dart';
import 'inscription_detail_screen.dart';

class DictionaryDetailScreen extends StatefulWidget {
  final DictionaryEntry entry;

  const DictionaryDetailScreen({super.key, required this.entry});

  @override
  State<DictionaryDetailScreen> createState() => _DictionaryDetailScreenState();
}

class _DictionaryDetailScreenState extends State<DictionaryDetailScreen> with SingleTickerProviderStateMixin {
  final DictionaryService _dictionaryService = DictionaryService();
  List<DictionaryEntry> _relatedWords = [];
  late TabController _tabController;
  
  static const maroonColor = Color(0xFF8B1538);
  static const goldColor = Color(0xFFD4A574);
  static const darkMaroon = Color(0xFF5C0F26);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadRelatedWords();
  }

  Future<void> _loadRelatedWords() async {
    final related = await _dictionaryService.getRelatedWords(widget.entry.id);
    setState(() {
      _relatedWords = related;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Chi tiết từ'),
        backgroundColor: maroonColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildHeader(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildMeaningTab(),
                _buildExamplesTab(),
                _buildUsageTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [maroonColor, darkMaroon],
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.entry.champaWord,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.entry.latinTranscription,
            style: const TextStyle(
              fontSize: 18,
              color: Colors.white70,
              fontStyle: FontStyle.italic,
            ),
          ),
          if (widget.entry.wordType.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: goldColor.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: goldColor, width: 2),
              ),
              child: Text(
                widget.entry.wordType,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: maroonColor,
        unselectedLabelColor: Colors.grey,
        indicatorColor: maroonColor,
        indicatorWeight: 3,
        tabs: const [
          Tab(text: 'Nghĩa', icon: Icon(Icons.info_outline)),
          Tab(text: 'Ví dụ', icon: Icon(Icons.format_quote)),
          Tab(text: 'Sử dụng', icon: Icon(Icons.history_edu)),
        ],
      ),
    );
  }

  Widget _buildMeaningTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSection(
            'Nghĩa tiếng Việt',
            Icons.language,
            widget.entry.vietnameseMeaning,
          ),
          if (widget.entry.englishMeaning.isNotEmpty) ...[
            const SizedBox(height: 24),
            _buildSection(
              'English Meaning',
              Icons.translate,
              widget.entry.englishMeaning,
            ),
          ],
          if (widget.entry.etymology.isNotEmpty) ...[
            const SizedBox(height: 24),
            _buildSection(
              'Nguồn gốc',
              Icons.source,
              widget.entry.etymology,
            ),
          ],
          if (widget.entry.usageCount > 0) ...[
            const SizedBox(height: 24),
            _buildStatCard(),
          ],
          if (_relatedWords.isNotEmpty) ...[
            const SizedBox(height: 24),
            _buildRelatedWords(),
          ],
        ],
      ),
    );
  }

  Widget _buildExamplesTab() {
    if (widget.entry.examples.isEmpty) {
      return _buildEmptyState('Chưa có ví dụ', Icons.format_quote);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.entry.examples.length,
      itemBuilder: (context, index) {
        return _buildExampleCard(widget.entry.examples[index], index + 1);
      },
    );
  }

  Widget _buildUsageTab() {
    if (widget.entry.usageInInscriptions.isEmpty) {
      return _buildEmptyState(
        'Chưa có thông tin sử dụng trong bia',
        Icons.history_edu,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.entry.usageInInscriptions.length,
      itemBuilder: (context, index) {
        return _buildUsageCard(widget.entry.usageInInscriptions[index]);
      },
    );
  }

  Widget _buildSection(String title, IconData icon, String content) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: goldColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: maroonColor, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: darkMaroon,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            content,
            style: const TextStyle(
              fontSize: 16,
              height: 1.6,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            goldColor.withOpacity(0.2),
            goldColor.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: goldColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: maroonColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.bar_chart,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tần suất xuất hiện',
                  style: TextStyle(
                    fontSize: 14,
                    color: darkMaroon,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.entry.usageCount} lần trong toàn bộ corpus',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: maroonColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRelatedWords() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: goldColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.link, color: maroonColor, size: 20),
            ),
            const SizedBox(width: 12),
            const Text(
              'Từ liên quan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: darkMaroon,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _relatedWords.map((word) {
            return ActionChip(
              label: Text(word.latinTranscription),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DictionaryDetailScreen(entry: word),
                  ),
                );
              },
              backgroundColor: goldColor.withOpacity(0.1),
              side: BorderSide(color: goldColor),
              labelStyle: const TextStyle(
                color: maroonColor,
                fontWeight: FontWeight.bold,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildExampleCard(String example, int number) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: goldColor.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: goldColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$number',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: maroonColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              example,
              style: const TextStyle(
                fontSize: 16,
                fontStyle: FontStyle.italic,
                color: Colors.black87,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsageCard(InscriptionUsage usage) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          // Navigate to inscription detail if available
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Xem chi tiết bia: ${usage.inscriptionName}'),
              backgroundColor: maroonColor,
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: maroonColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.article,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          usage.inscriptionName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: darkMaroon,
                          ),
                        ),
                        if (usage.lineNumber > 0) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Dòng ${usage.lineNumber}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.grey.shade400,
                  ),
                ],
              ),
              if (usage.context.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: goldColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    usage.context,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
              if (usage.fullText.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Text(
                    usage.fullText,
                    style: TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey.shade800,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
