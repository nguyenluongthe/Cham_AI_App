import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/inscription_model.dart';

class InscriptionDetailScreen extends StatelessWidget {
  final InscriptionModel inscription;

  const InscriptionDetailScreen({super.key, required this.inscription});

  // Màu sắc theme
  static const maroonColor = Color(0xFF8B1538);
  static const goldColor = Color(0xFFD4A574);
  static const darkMaroon = Color(0xFF5C0F26);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImageSection(context),
                _buildInfoSection(),
                _buildOverviewSection(),
                _buildHistorySection(),
                _buildLatinTextSection(),
                _buildEnglishTextSection(),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 200.0,
      floating: false,
      pinned: true,
      backgroundColor: maroonColor,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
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
            ],
          ),
        ),
        title: Text(
          inscription.name,
          style: const TextStyle(
            fontSize: 18,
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
      ),
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.share, color: Colors.white),
            onPressed: () {
              // TODO: Implement share
            },
          ),
        ),
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.favorite_border, color: Colors.white),
            onPressed: () {
              // TODO: Implement favorite
            },
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildImageSection(BuildContext context) {
    // Tạo placeholder image URL từ Unsplash với keywords liên quan Champa
    final placeholderUrl = inscription.imageUrl != null && 
                           inscription.imageUrl!.isNotEmpty
        ? inscription.imageUrl!
        : 'https://images.unsplash.com/photo-1548013146-72479768bada?w=800&q=80'; // Ảnh temple/heritage mặc định
    
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: maroonColor.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            Container(
              height: 350,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    goldColor.withOpacity(0.1),
                    Colors.grey.shade50,
                  ],
                ),
              ),
              child: Hero(
                tag: 'inscription_${inscription.stt}',
                child: CachedNetworkImage(
                  imageUrl: placeholderUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          color: maroonColor,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Đang tải ảnh...',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          maroonColor.withOpacity(0.7),
                          goldColor.withOpacity(0.5),
                        ],
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.temple_buddhist_rounded,
                            size: 100,
                            color: Colors.white.withOpacity(0.8),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            inscription.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            maroonColor.withOpacity(0.1),
            goldColor.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: goldColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  inscription.fileName,
                  style: TextStyle(
                    fontSize: 12,
                    color: maroonColor.withOpacity(0.7),
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            inscription.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: darkMaroon,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewSection() {
    if (inscription.overview.isEmpty) return const SizedBox();

    return _buildSection(
      title: 'Tổng quan',
      icon: Icons.info_outline,
      content: inscription.overview,
      color: maroonColor,
    );
  }

  Widget _buildHistorySection() {
    if (inscription.history.isEmpty) return const SizedBox();

    return _buildSection(
      title: 'Lịch sử',
      icon: Icons.history_edu,
      content: inscription.history,
      color: goldColor,
    );
  }

  Widget _buildLatinTextSection() {
    if (inscription.latinText.isEmpty) return const SizedBox();

    return _buildSection(
      title: 'Chữ La-tinh',
      icon: Icons.text_fields,
      content: inscription.latinText,
      color: maroonColor,
      isMonospace: true,
    );
  }

  Widget _buildEnglishTextSection() {
    if (inscription.englishText.isEmpty) return const SizedBox();

    return _buildSection(
      title: 'Dịch tiếng Anh',
      icon: Icons.translate,
      content: inscription.englishText,
      color: darkMaroon,
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required String content,
    required Color color,
    bool isMonospace = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color,
                      color.withOpacity(0.7),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.03),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: color.withOpacity(0.1),
                width: 1,
              ),
            ),
            child: Text(
              content,
              style: TextStyle(
                fontSize: 15,
                height: 1.7,
                color: Colors.grey.shade800,
                fontFamily: isMonospace ? 'monospace' : null,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
