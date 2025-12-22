import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/inscription_model.dart';
import '../providers/inscription_provider.dart';
import '../utils/responsive_helper.dart';
import 'inscription_detail_screen.dart';

class HeritageMapScreen extends StatefulWidget {
  const HeritageMapScreen({super.key});

  @override
  State<HeritageMapScreen> createState() => _HeritageMapScreenState();
}

class _HeritageMapScreenState extends State<HeritageMapScreen> {
  bool _showTourPanel = false;
  int _currentTourStep = 0;
  int? _selectedSiteIndex;

  // Danh sách các địa điểm di sản Champa
  final List<Map<String, dynamic>> _heritageSites = [
    {
      'name': 'Mỹ Sơn',
      'location': 'Quảng Nam',
      'lat': 15.7645,
      'lng': 108.1233,
      'description': 'Thánh địa Champa lớn nhất, Di sản Văn hóa Thế giới UNESCO',
      'inscriptions': ['C.75', 'C.96', 'C.30'],
    },
    {
      'name': 'Pô Nagar',
      'location': 'Nha Trang, Khánh Hòa',
      'lat': 12.2653,
      'lng': 109.1959,
      'description': 'Tháp thờ nữ thần Thiên Y Thánh Mẫu',
      'inscriptions': ['C.87', 'C.88'],
    },
    {
      'name': 'Pô Klong Garai',
      'location': 'Phan Rang, Ninh Thuận',
      'lat': 11.6833,
      'lng': 108.9833,
      'description': 'Tháp thờ vua Pô Klong Garai',
      'inscriptions': ['C.33'],
    },
    {
      'name': 'Pô Romê',
      'location': 'Phan Rang, Ninh Thuận',
      'lat': 11.5333,
      'lng': 108.9833,
      'description': 'Tháp thờ vua cuối cùng của Champa',
      'inscriptions': ['C.11'],
    },
    {
      'name': 'Chiên Đàn',
      'location': 'Quảng Nam',
      'lat': 15.5667,
      'lng': 108.4833,
      'description': 'Thánh địa Indrapura thế kỷ 9-10',
      'inscriptions': ['C.25', 'C.26'],
    },
    {
      'name': 'Đồng Dương',
      'location': 'Quảng Nam',
      'lat': 15.6333,
      'lng': 108.2167,
      'description': 'Trung tâm Phật giáo Champa',
      'inscriptions': ['C.74'],
    },
  ];

  @override
  void initState() {
    super.initState();
  }

  Future<void> _openInGoogleMaps(double lat, double lng, String name) async {
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _showSiteDetail(
      Map<String, dynamic> site, List<InscriptionModel> inscriptions) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      site['name'],
                      style: TextStyle(
                        fontSize: ResponsiveHelper.getTitleSize(context),
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF8B1538),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          site['location'],
                          style: TextStyle(
                            fontSize: ResponsiveHelper.getBodySize(context),
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      site['description'],
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Bia đá tại địa điểm này (${inscriptions.length})',
                      style: TextStyle(
                        fontSize: ResponsiveHelper.getBodySize(context) + 2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (inscriptions.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: Text(
                            'Chưa có dữ liệu bia cho địa điểm này',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      ...inscriptions.map((inscription) => Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF8B1538)
                                      .withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.description,
                                  color: Color(0xFF8B1538),
                                ),
                              ),
                              title: Text(
                                inscription.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                inscription.overview.length > 80
                                    ? '${inscription.overview.substring(0, 80)}...'
                                    : inscription.overview,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        InscriptionDetailScreen(
                                            inscription: inscription),
                                  ),
                                );
                              },
                            ),
                          )),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startTour() {
    setState(() {
      _showTourPanel = true;
      _currentTourStep = 0;
      _selectedSiteIndex = 0;
    });
  }

  void _moveToTourStep(int step) {
    if (step < 0 || step >= _heritageSites.length) return;

    setState(() {
      _currentTourStep = step;
      _selectedSiteIndex = step;
    });
  }

  @override
  Widget build(BuildContext context) {
    final padding = ResponsiveHelper.getPadding(context);
    final titleSize = ResponsiveHelper.getTitleSize(context);
    final bodySize = ResponsiveHelper.getBodySize(context);
    final spacing = ResponsiveHelper.getSpacing(context);
    
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF8F0),
              Color(0xFFFFF5E8),
            ],
          ),
        ),
        child: Column(
          children: [
            // Artistic Header
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFA4083C), Color(0xFFC57B30)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(padding, 16, padding, padding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(spacing / 2),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.temple_buddhist_rounded,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                    ),
                                    SizedBox(width: spacing),
                                    Expanded(
                                      child: Text(
                                        'Champa Heritage Explorer',
                                        style: TextStyle(
                                          fontSize: titleSize + 2,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: spacing),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: spacing,
                                    vertical: spacing / 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.25),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.explore_rounded,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                      SizedBox(width: spacing / 3),
                                      Flexible(
                                        child: Text(
                                          'Khám phá huyền thoại Champa',
                                          style: TextStyle(
                                            fontSize: bodySize - 1,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: spacing),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: _startTour,
                                borderRadius: BorderRadius.circular(16),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: padding,
                                    vertical: spacing,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.route_rounded,
                                        size: 18,
                                        color: Color(0xFFA4083C),
                                      ),
                                      SizedBox(width: spacing / 2),
                                      Text(
                                        'Bắt đầu Tour',
                                        style: TextStyle(
                                          fontSize: bodySize,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFFA4083C),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: spacing),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildStatChip(
                              icon: Icons.location_on_rounded,
                              label: '6 Di tích',
                            ),
                            SizedBox(width: spacing / 2),
                            _buildStatChip(
                              icon: Icons.description_rounded,
                              label: 'Hàng trăm bia đá',
                            ),
                            SizedBox(width: spacing / 2),
                            _buildStatChip(
                              icon: Icons.workspace_premium_rounded,
                              label: 'UNESCO',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Site List - Travel Card Style
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(padding),
                itemCount: _heritageSites.length,
                itemBuilder: (context, index) {
                  final site = _heritageSites[index];
                  final isSelected = _selectedSiteIndex == index;
                  final provider = Provider.of<InscriptionProvider>(context);
                  final siteInscriptions = provider.allInscriptions.where((inscription) {
                    return site['inscriptions'].any((code) =>
                        inscription.name.contains(code) || inscription.stt == code);
                  }).toList();

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: EdgeInsets.only(bottom: spacing),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: isSelected
                              ? const Color(0xFFA4083C).withOpacity(0.3)
                              : Colors.black.withOpacity(0.08),
                          blurRadius: isSelected ? 20 : 12,
                          offset: Offset(0, isSelected ? 8 : 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedSiteIndex = index;
                          });
                          _showSiteDetail(site, siteInscriptions);
                        },
                        borderRadius: BorderRadius.circular(28),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(28),
                            border: isSelected
                                ? Border.all(
                                    color: const Color(0xFFA4083C),
                                    width: 2.5,
                                  )
                                : null,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Hero Image Section
                              Stack(
                                children: [
                                  // Background Image Placeholder with Gradient
                                  Container(
                                    height: 220,
                                    decoration: BoxDecoration(
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(28),
                                        topRight: Radius.circular(28),
                                      ),
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          _getSiteColor(index).withOpacity(0.7),
                                          _getSiteColor(index),
                                        ],
                                      ),
                                    ),
                                    child: Stack(
                                      children: [
                                        // Pattern Overlay
                                        Positioned.fill(
                                          child: Opacity(
                                            opacity: 0.1,
                                            child: Icon(
                                              Icons.temple_buddhist_rounded,
                                              size: 120,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        // Gradient Overlay
                                        Positioned.fill(
                                          child: Container(
                                            decoration: BoxDecoration(
                                              borderRadius: const BorderRadius.only(
                                                topLeft: Radius.circular(28),
                                                topRight: Radius.circular(28),
                                              ),
                                              gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Colors.transparent,
                                                  Colors.black.withOpacity(0.6),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Content Overlay
                                  Positioned(
                                    left: padding,
                                    right: padding,
                                    bottom: padding,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Title
                                        Text(
                                          site['name'],
                                          style: TextStyle(
                                            fontSize: titleSize + 4,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                            letterSpacing: 0.5,
                                            shadows: [
                                              Shadow(
                                                color: Colors.black45,
                                                offset: Offset(0, 2),
                                                blurRadius: 4,
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: spacing / 2),
                                        // Location
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                color: Colors.white.withOpacity(0.25),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: const Icon(
                                                Icons.location_on_rounded,
                                                size: 14,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                site['location'],
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w500,
                                                  shadows: [
                                                    Shadow(
                                                      color: Colors.black45,
                                                      offset: Offset(0, 1),
                                                      blurRadius: 2,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Badge Corner
                                  Positioned(
                                    top: 16,
                                    right: 16,
                                    child: _buildHeritageBadge(index),
                                  ),
                                ],
                              ),
                              // Content Section
                              Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Description
                                    Text(
                                      site['description'],
                                      style: TextStyle(
                                        fontSize: 15,
                                        height: 1.6,
                                        color: Colors.grey[800],
                                      ),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 16),
                                    // Stats Row
                                    _buildInfoChip(
                                      icon: Icons.temple_buddhist_rounded,
                                      label: 'Thánh địa Champa',
                                      color: const Color(0xFFC57B30),
                                    ),
                                    const SizedBox(height: 16),
                                    // Action Buttons
                                    Row(
                                      children: [
                                        Expanded(
                                          flex: 3,
                                          child: ElevatedButton.icon(
                                            onPressed: () => _openInGoogleMaps(
                                              site['lat'],
                                              site['lng'],
                                              site['name'],
                                            ),
                                            icon: const Icon(Icons.explore_rounded, size: 18),
                                            label: const Text('Khám phá vị trí'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(0xFFA4083C),
                                              foregroundColor: Colors.white,
                                              padding: const EdgeInsets.symmetric(vertical: 14),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(16),
                                              ),
                                              elevation: 0,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          flex: 2,
                                          child: OutlinedButton.icon(
                                            onPressed: () {
                                              setState(() {
                                                _selectedSiteIndex = index;
                                              });
                                              _showSiteDetail(site, siteInscriptions);
                                            },
                                            icon: const Icon(Icons.info_outline_rounded, size: 18),
                                            label: const Text('Chi tiết'),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: const Color(0xFFA4083C),
                                              side: const BorderSide(
                                                color: Color(0xFFA4083C),
                                                width: 1.5,
                                              ),
                                              padding: const EdgeInsets.symmetric(vertical: 14),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(16),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Tour Panel - Enhanced Design
            if (_showTourPanel)
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white,
                      const Color(0xFFFFF8F0),
                    ],
                  ),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(32)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 20,
                      offset: const Offset(0, -8),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Drag Handle
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 16),
                        width: 50,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header with Close
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFFA4083C), Color(0xFFC57B30)],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFA4083C).withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.route_rounded,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Tour Khám Phá',
                                        style: TextStyle(
                                          fontSize: titleSize,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFFA4083C),
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      Text(
                                        'Điểm ${_currentTourStep + 1}/${_heritageSites.length} • Hành trình Champa',
                                        style: TextStyle(
                                          fontSize: bodySize - 1,
                                          color: Colors.grey[600],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _showTourPanel = false;
                                    });
                                  },
                                  icon: Icon(Icons.close_rounded, color: Colors.grey[600]),
                                  iconSize: 28,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // Progress Indicator
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: (_currentTourStep + 1) / _heritageSites.length,
                                backgroundColor: Colors.grey[200],
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFFA4083C),
                                ),
                                minHeight: 8,
                              ),
                            ),
                            const SizedBox(height: 20),
                            // Site Card
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    _getSiteColor(_currentTourStep).withOpacity(0.15),
                                    _getSiteColor(_currentTourStep).withOpacity(0.05),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _getSiteColor(_currentTourStep).withOpacity(0.3),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _heritageSites[_currentTourStep]['name'],
                                          style: TextStyle(
                                            fontSize: titleSize - 2,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFFA4083C),
                                          ),
                                        ),
                                      ),
                                      _buildHeritageBadge(_currentTourStep),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.location_on_rounded,
                                        size: 18,
                                        color: Colors.grey[700],
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          _heritageSites[_currentTourStep]['location'],
                                          style: TextStyle(
                                            fontSize: bodySize,
                                            color: Colors.grey[700],
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    _heritageSites[_currentTourStep]['description'],
                                    style: TextStyle(
                                      fontSize: 15,
                                      height: 1.6,
                                      color: Colors.grey[800],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            // Navigation Buttons
                            Row(
                              children: [
                                if (_currentTourStep > 0)
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => _moveToTourStep(_currentTourStep - 1),
                                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                                      label: const Text('Trước'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(0xFFA4083C),
                                        side: const BorderSide(
                                          color: Color(0xFFA4083C),
                                          width: 1.5,
                                        ),
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                      ),
                                    ),
                                  ),
                                if (_currentTourStep > 0) const SizedBox(width: 12),
                                if (_currentTourStep < _heritageSites.length - 1)
                                  Expanded(
                                    flex: 2,
                                    child: ElevatedButton.icon(
                                      onPressed: () => _moveToTourStep(_currentTourStep + 1),
                                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                                      label: const Text('Tiếp theo'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFFA4083C),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(vertical: 16),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        elevation: 0,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // View Details Button
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  final provider = Provider.of<InscriptionProvider>(
                                      context, listen: false);
                                  final site = _heritageSites[_currentTourStep];
                                  final siteInscriptions = provider.allInscriptions
                                      .where((inscription) {
                                    return site['inscriptions'].any((code) =>
                                        inscription.name.contains(code) ||
                                        inscription.stt == code);
                                  }).toList();
                                  _showSiteDetail(site, siteInscriptions);
                                },
                                icon: const Icon(Icons.article_rounded, size: 18),
                                label: const Text('Xem danh sách bia đá'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFFC57B30),
                                  side: const BorderSide(
                                    color: Color(0xFFC57B30),
                                    width: 1.5,
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Helper Methods for UI
  Widget _buildStatChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeritageBadge(int index) {
    final badges = [
      {'icon': Icons.workspace_premium_rounded, 'label': 'UNESCO', 'color': Color(0xFFFFD700)},
      {'icon': Icons.star_rounded, 'label': 'Di tích QG', 'color': Color(0xFFFFA726)},
      {'icon': Icons.apartment_rounded, 'label': 'Cấp QG', 'color': Color(0xFF66BB6A)},
      {'icon': Icons.temple_buddhist_rounded, 'label': 'Thánh địa', 'color': Color(0xFFA4083C)},
      {'icon': Icons.local_library_rounded, 'label': 'Văn hóa', 'color': Color(0xFF42A5F5)},
      {'icon': Icons.history_edu_rounded, 'label': 'Lịch sử', 'color': Color(0xFF9C27B0)},
    ];
    
    final badge = badges[index % badges.length];
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (badge['color'] as Color).withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            badge['icon'] as IconData,
            size: 14,
            color: badge['color'] as Color,
          ),
          const SizedBox(width: 4),
          Text(
            badge['label'] as String,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: badge['color'] as Color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color _getSiteColor(int index) {
    final colors = [
      const Color(0xFFA4083C), // Mỹ Sơn - Đỏ Champa
      const Color(0xFFC57B30), // Pô Nagar - Vàng đất
      const Color(0xFF8B4513), // Pô Klong Garai - Nâu đất nung
      const Color(0xFFD4A574), // Pô Romê - Vàng cát
      const Color(0xFF9C4A1A), // Chiên Đàn - Đỏ gạch
      const Color(0xFFB8860B), // Đồng Dương - Vàng đồng
    ];
    return colors[index % colors.length];
  }
}
