import 'package:flutter/material.dart';
import '../models/dictionary_entry_model.dart';
import '../services/dictionary_service.dart';
import 'dictionary_detail_screen.dart';

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key});

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  final DictionaryService _dictionaryService = DictionaryService();
  final TextEditingController _searchController = TextEditingController();
  
  List<DictionaryEntry> _searchResults = [];
  List<SearchHistory> _searchHistory = [];
  List<DictionaryEntry> _popularWords = [];
  bool _isLoading = false;
  bool _showHistory = true;
  
  String _selectedSearchType = 'all'; // 'all', 'latin', 'vietnamese', 'champa'
  
  static const maroonColor = Color(0xFF8B1538);
  static const goldColor = Color(0xFFD4A574);
  static const darkMaroon = Color(0xFF5C0F26);

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final history = await _dictionaryService.getSearchHistory();
    final popular = await _dictionaryService.getMostUsedWords(limit: 10);
    
    setState(() {
      _searchHistory = history;
      _popularWords = popular;
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _showHistory = true;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _showHistory = false;
    });

    List<DictionaryEntry> results;
    
    switch (_selectedSearchType) {
      case 'latin':
        results = await _dictionaryService.searchByLatin(query);
        await _dictionaryService.saveSearchHistory(query, 'latin');
        break;
      case 'vietnamese':
        results = await _dictionaryService.searchByVietnamese(query);
        await _dictionaryService.saveSearchHistory(query, 'vietnamese');
        break;
      case 'champa':
        results = await _dictionaryService.searchByChampa(query);
        await _dictionaryService.saveSearchHistory(query, 'champa');
        break;
      default:
        results = await _dictionaryService.searchAll(query);
        await _dictionaryService.saveSearchHistory(query, 'all');
    }

    setState(() {
      _searchResults = results;
      _isLoading = false;
    });

    await _loadInitialData(); // Refresh history
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Column(
              children: [
                _buildSearchBar(),
                _buildSearchTypeSelector(),
              ],
            ),
          ),
          if (_showHistory)
            ..._buildHistorySection()
          else if (_isLoading)
            SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(color: maroonColor),
              ),
            )
          else if (_searchResults.isEmpty)
            _buildEmptyResults()
          else
            _buildSearchResults(),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 180.0,
      floating: false,
      pinned: true,
      backgroundColor: maroonColor,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [maroonColor, darkMaroon],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -50,
                top: -50,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: goldColor.withOpacity(0.1),
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Icon(Icons.book, size: 48, color: goldColor),
                    const SizedBox(height: 12),
                    const Text(
                      'Từ điển Chăm',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black26,
                            offset: Offset(0, 2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Champa Dictionary',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: maroonColor.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _performSearch,
        decoration: InputDecoration(
          hintText: 'Nhập từ cần tra cứu...',
          hintStyle: TextStyle(color: Colors.grey.shade400),
          prefixIcon: Icon(Icons.search, color: maroonColor),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: Colors.grey.shade400),
                  onPressed: () {
                    _searchController.clear();
                    _performSearch('');
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchTypeSelector() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildTypeChip('Tất cả', 'all'),
            const SizedBox(width: 8),
            _buildTypeChip('Latin', 'latin'),
            const SizedBox(width: 8),
            _buildTypeChip('Tiếng Việt', 'vietnamese'),
            const SizedBox(width: 8),
            _buildTypeChip('Chữ Chăm', 'champa'),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeChip(String label, String type) {
    final isSelected = _selectedSearchType == type;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedSearchType = type;
          if (_searchController.text.isNotEmpty) {
            _performSearch(_searchController.text);
          }
        });
      },
      backgroundColor: Colors.white,
      selectedColor: goldColor.withOpacity(0.3),
      checkmarkColor: maroonColor,
      labelStyle: TextStyle(
        color: isSelected ? maroonColor : Colors.grey.shade700,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      side: BorderSide(
        color: isSelected ? maroonColor : Colors.grey.shade300,
        width: isSelected ? 2 : 1,
      ),
    );
  }

  List<Widget> _buildHistorySection() {
    return [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_searchHistory.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Lịch sử tra cứu',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: darkMaroon,
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        await _dictionaryService.clearSearchHistory();
                        await _loadInitialData();
                      },
                      child: const Text('Xóa tất cả'),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _searchHistory.take(10).length,
                  itemBuilder: (context, index) {
                    final history = _searchHistory[index];
                    return _buildHistoryChip(history);
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Từ phổ biến',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: darkMaroon,
                ),
              ),
            ),
          ],
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              return _buildDictionaryCard(_popularWords[index]);
            },
            childCount: _popularWords.length,
          ),
        ),
      ),
    ];
  }

  Widget _buildHistoryChip(SearchHistory history) {
    IconData icon;
    switch (history.searchType) {
      case 'latin':
        icon = Icons.translate;
        break;
      case 'vietnamese':
        icon = Icons.language;
        break;
      case 'champa':
        icon = Icons.text_fields;
        break;
      default:
        icon = Icons.search;
    }

    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: Icon(icon, size: 16, color: maroonColor),
        label: Text(history.searchTerm),
        onPressed: () {
          _searchController.text = history.searchTerm;
          _performSearch(history.searchTerm);
        },
        backgroundColor: goldColor.withOpacity(0.1),
        side: BorderSide(color: goldColor),
      ),
    );
  }

  Widget _buildSearchResults() {
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            return _buildDictionaryCard(_searchResults[index]);
          },
          childCount: _searchResults.length,
        ),
      ),
    );
  }

  Widget _buildDictionaryCard(DictionaryEntry entry) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DictionaryDetailScreen(entry: entry),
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.champaWord,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: darkMaroon,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          entry.latinTranscription,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (entry.wordType.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: goldColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: goldColor),
                      ),
                      child: Text(
                        entry.wordType,
                        style: const TextStyle(
                          fontSize: 11,
                          color: maroonColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                entry.vietnameseMeaning,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
              if (entry.englishMeaning.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  entry.englishMeaning,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
              if (entry.usageCount > 0) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.bar_chart,
                      size: 16,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Xuất hiện ${entry.usageCount} lần trong corpus',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyResults() {
    return SliverFillRemaining(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Không tìm thấy kết quả',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Thử thay đổi từ khóa hoặc loại tìm kiếm',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
