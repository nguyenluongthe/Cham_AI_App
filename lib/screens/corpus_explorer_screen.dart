import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/inscription_model.dart';
import '../providers/inscription_provider.dart';
import 'inscription_detail_screen.dart';

class CorpusExplorerScreen extends StatefulWidget {
  const CorpusExplorerScreen({super.key});

  @override
  State<CorpusExplorerScreen> createState() => _CorpusExplorerScreenState();
}

class _CorpusExplorerScreenState extends State<CorpusExplorerScreen> {
  // Màu sắc theme
  static const maroonColor = Color(0xFF8B1538);
  static const goldColor = Color(0xFFD4A574);
  static const darkMaroon = Color(0xFF5C0F26);

  String _searchQuery = '';
  String? _selectedLocation;
  String? _selectedPeriod;
  String? _selectedKing;

  final List<String> _locations = [
    'Tất cả',
    'Mỹ Sơn',
    'Ninh Thuận',
    'Bình Định',
    'Quảng Nam',
    'Đà Nẵng',
    'Khánh Hòa',
  ];

  final List<String> _periods = [
    'Tất cả',
    'Thế kỷ 4-7',
    'Thế kỷ 8-10',
    'Thế kỷ 11-13',
    'Thế kỷ 14-15',
  ];

  final List<String> _kings = [
    'Tất cả',
    'Bhadravarman',
    'Vikrantavarman',
    'Prakasadharma',
    'Jaya Indravarman',
    'Khác',
  ];

  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    // Load dữ liệu khi màn hình được khởi tạo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<InscriptionProvider>(context, listen: false).loadInscriptions();
    });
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
                _buildFilterButton(),
                if (_showFilters) _buildFilters(),
                _buildActiveFiltersChips(),
              ],
            ),
          ),
          _buildInscriptionGrid(),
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
              colors: [
                maroonColor,
                darkMaroon,
              ],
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
              Positioned(
                left: -30,
                bottom: -30,
                child: Container(
                  width: 150,
                  height: 150,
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
                    Icon(
                      Icons.library_books,
                      size: 48,
                      color: goldColor,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Thư viện Bia',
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
                      'Corpus Explorer',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        title: const Text(
          'Thư viện Bia',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: goldColor.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: maroonColor.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Tìm kiếm bia đá...',
          hintStyle: TextStyle(color: Colors.grey.shade400),
          border: InputBorder.none,
          icon: Icon(Icons.search, color: maroonColor),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: Colors.grey.shade400),
                  onPressed: () {
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildFilterButton() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ElevatedButton.icon(
        onPressed: () {
          setState(() {
            _showFilters = !_showFilters;
          });
        },
        icon: Icon(
          _showFilters ? Icons.filter_alt : Icons.filter_alt_outlined,
          color: Colors.white,
        ),
        label: Text(
          _showFilters ? 'Ẩn bộ lọc' : 'Hiện bộ lọc',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: maroonColor,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: goldColor.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: maroonColor.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFilterSection(
            title: 'Địa điểm',
            icon: Icons.location_on,
            items: _locations,
            selectedValue: _selectedLocation ?? 'Tất cả',
            onChanged: (value) {
              setState(() {
                _selectedLocation = value == 'Tất cả' ? null : value;
              });
            },
          ),
          const Divider(height: 32),
          _buildFilterSection(
            title: 'Niên đại',
            icon: Icons.calendar_today,
            items: _periods,
            selectedValue: _selectedPeriod ?? 'Tất cả',
            onChanged: (value) {
              setState(() {
                _selectedPeriod = value == 'Tất cả' ? null : value;
              });
            },
          ),
          const Divider(height: 32),
          _buildFilterSection(
            title: 'Vua / Sự kiện',
            icon: Icons.person,
            items: _kings,
            selectedValue: _selectedKing ?? 'Tất cả',
            onChanged: (value) {
              setState(() {
                _selectedKing = value == 'Tất cả' ? null : value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection({
    required String title,
    required IconData icon,
    required List<String> items,
    required String selectedValue,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: maroonColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: maroonColor, size: 20),
            ),
            const SizedBox(width: 12),
            Text(
              title,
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
          children: items.map((item) {
            final isSelected = item == selectedValue;
            return ChoiceChip(
              label: Text(item),
              selected: isSelected,
              onSelected: (selected) {
                onChanged(selected ? item : 'Tất cả');
              },
              selectedColor: maroonColor,
              backgroundColor: Colors.grey.shade100,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.grey.shade700,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected ? maroonColor : Colors.grey.shade300,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildActiveFiltersChips() {
    final activeFilters = <Widget>[];

    if (_selectedLocation != null) {
      activeFilters.add(_buildFilterChip(
        label: _selectedLocation!,
        icon: Icons.location_on,
        onRemove: () => setState(() => _selectedLocation = null),
      ));
    }

    if (_selectedPeriod != null) {
      activeFilters.add(_buildFilterChip(
        label: _selectedPeriod!,
        icon: Icons.calendar_today,
        onRemove: () => setState(() => _selectedPeriod = null),
      ));
    }

    if (_selectedKing != null) {
      activeFilters.add(_buildFilterChip(
        label: _selectedKing!,
        icon: Icons.person,
        onRemove: () => setState(() => _selectedKing = null),
      ));
    }

    if (activeFilters.isEmpty) return const SizedBox();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Bộ lọc đang áp dụng:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: darkMaroon,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _selectedLocation = null;
                    _selectedPeriod = null;
                    _selectedKing = null;
                  });
                },
                icon: const Icon(Icons.clear_all, size: 18),
                label: const Text('Xóa tất cả'),
                style: TextButton.styleFrom(
                  foregroundColor: maroonColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: activeFilters,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required IconData icon,
    required VoidCallback onRemove,
  }) {
    return Chip(
      avatar: Icon(icon, size: 18, color: Colors.white),
      label: Text(label),
      deleteIcon: const Icon(Icons.close, size: 18),
      onDeleted: onRemove,
      backgroundColor: maroonColor,
      labelStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  Widget _buildInscriptionGrid() {
    return Consumer<InscriptionProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return SliverFillRemaining(
            child: Center(
              child: CircularProgressIndicator(color: maroonColor),
            ),
          );
        }

        if (provider.error?.isNotEmpty ?? false) {
          return SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline,
                      size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'Lỗi: ${provider.error}',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.loadInscriptions(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: maroonColor,
                    ),
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            ),
          );
        }

        final filteredInscriptions =
            _getFilteredInscriptions(provider.inscriptions);

        if (filteredInscriptions.isEmpty) {
          return SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'Không tìm thấy bia nào',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Thử thay đổi bộ lọc hoặc từ khóa tìm kiếm',
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final inscription = filteredInscriptions[index];
                return _buildInscriptionCard(inscription);
              },
              childCount: filteredInscriptions.length,
            ),
          ),
        );
      },
    );
  }

  Widget _buildInscriptionCard(InscriptionModel inscription) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                InscriptionDetailScreen(inscription: inscription),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: goldColor.withOpacity(0.3), width: 2),
          boxShadow: [
            BoxShadow(
              color: maroonColor.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image section
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      goldColor.withOpacity(0.1),
                      Colors.grey.shade50,
                    ],
                  ),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(14)),
                ),
                child: ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(14)),
                  child: inscription.imageUrl != null &&
                          inscription.imageUrl!.isNotEmpty
                      ? Image.network(
                          inscription.imageUrl!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Icon(
                                Icons.photo_library_outlined,
                                size: 40,
                                color: goldColor.withOpacity(0.5),
                              ),
                            );
                          },
                        )
                      : Center(
                          child: Icon(
                            Icons.photo_library_outlined,
                            size: 40,
                            color: goldColor.withOpacity(0.5),
                          ),
                        ),
                ),
              ),
            ),
            // Info section
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: maroonColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'STT: ${inscription.stt}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    inscription.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: darkMaroon,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    inscription.fileName,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<InscriptionModel> _getFilteredInscriptions(
      List<InscriptionModel> inscriptions) {
    return inscriptions.where((inscription) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesName = inscription.name.toLowerCase().contains(query);
        final matchesFileName =
            inscription.fileName.toLowerCase().contains(query);
        final matchesOverview =
            inscription.overview.toLowerCase().contains(query);
        if (!matchesName && !matchesFileName && !matchesOverview) {
          return false;
        }
      }

      // Location filter
      if (_selectedLocation != null) {
        if (!inscription.name.contains(_selectedLocation!) &&
            !inscription.overview.contains(_selectedLocation!)) {
          return false;
        }
      }

      // Period filter
      if (_selectedPeriod != null) {
        // Simple period matching - you can enhance this
        if (!inscription.history
            .contains(_selectedPeriod!.replaceAll('Thế kỷ ', ''))) {
          return false;
        }
      }

      // King filter
      if (_selectedKing != null) {
        if (!inscription.history.contains(_selectedKing!) &&
            !inscription.overview.contains(_selectedKing!)) {
          return false;
        }
      }

      return true;
    }).toList();
  }
}
