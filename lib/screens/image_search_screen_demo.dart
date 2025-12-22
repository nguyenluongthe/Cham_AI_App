import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/image_search_service.dart';
import '../models/inscription_model.dart';
import 'inscription_detail_screen.dart';

/// Screen tìm kiếm bia Chăm bằng ảnh với "AI Magic" cho demo
class ImageSearchScreenDemo extends StatefulWidget {
  const ImageSearchScreenDemo({super.key});

  @override
  State<ImageSearchScreenDemo> createState() => _ImageSearchScreenDemoState();
}

class _ImageSearchScreenDemoState extends State<ImageSearchScreenDemo> {
  final ImageSearchService _imageSearchService = ImageSearchService();
  File? _selectedImage;  // For mobile
  XFile? _selectedXFile;  // For web
  bool _isAnalyzing = false;
  InscriptionModel? _foundInscription;
  String? _uploadedImageUrl;

  // DEMO MAGIC: Chọn ảnh → "AI Analysis" → Chọn kết quả
  Future<void> _pickImage(ImageSource source) async {
    // Bước 1: Chọn ảnh
    Map<String, dynamic>? result;

    if (source == ImageSource.camera) {
      result = await _imageSearchService.pickImageFromCamera();
    } else {
      result = await _imageSearchService.pickImageFromGallery();
    }

    if (result == null) return;

    // Lưu ảnh tạm
    setState(() {
      _selectedXFile = result!['xfile'] as XFile?;
      _selectedImage = result['file'] as File?;
      _foundInscription = null;
    });

    // Bước 2: "Phân tích AI" (Demo Magic)
    await _performAIAnalysis();
  }

  // Giả lập AI đang phân tích ảnh
  Future<void> _performAIAnalysis() async {
    setState(() {
      _isAnalyzing = true;
    });

    // Show loading với text đẹp
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 20),
              Text(
                'Đang phân tích ảnh bằng AI...',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade700,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Hệ thống đang nhận diện bia Chăm\ntừ hình ảnh của bạn',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );

    // Giả lập AI processing (2.5 giây)
    await Future.delayed(const Duration(milliseconds: 2500));

    // Đóng loading
    if (mounted) Navigator.pop(context);

    setState(() {
      _isAnalyzing = false;
    });

    // Lấy tất cả inscriptions
    final allInscriptions = await _imageSearchService.getAllInscriptions();

    if (allInscriptions.isEmpty) {
      if (mounted) {
        _showErrorDialog('Không tìm thấy dữ liệu trong hệ thống');
      }
      return;
    }

    // Show kết quả "AI phát hiện"
    if (mounted) {
      final selected = await _showAIResultsDialog(allInscriptions);
      
      if (selected != null) {
        await _uploadAndShowResult(selected);
      }
    }
  }

  // Dialog hiển thị kết quả "AI đã phát hiện"
  Future<InscriptionModel?> _showAIResultsDialog(
    List<InscriptionModel> inscriptions,
  ) async {
    return await showDialog<InscriptionModel>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.auto_awesome, color: Colors.orange.shade700),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Kết quả phân tích AI',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green.shade700, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tìm thấy ${inscriptions.length} bia Chăm phù hợp',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Vui lòng chọn bia Chăm phù hợp với ảnh của bạn:',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: inscriptions.length,
                  itemBuilder: (context, index) {
                    final inscription = inscriptions[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.orange.shade100,
                          child: Text(
                            inscription.stt,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange.shade700,
                            ),
                          ),
                        ),
                        title: Text(
                          inscription.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          inscription.overview,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.grey.shade400,
                        ),
                        onTap: () => Navigator.pop(context, inscription),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
        ],
      ),
    );
  }

  // Upload ảnh và hiển thị kết quả
  Future<void> _uploadAndShowResult(InscriptionModel inscription) async {
    setState(() {
      _isAnalyzing = true;
    });

    try {
      final fileToUpload = _selectedXFile ?? _selectedImage;
      
      // Upload ảnh
      final imageUrl = await _imageSearchService.uploadImage(
        fileToUpload!,
        inscription.stt,
      );

      setState(() {
        _isAnalyzing = false;
        _foundInscription = inscription;
        _uploadedImageUrl = imageUrl;
      });

      if (mounted && imageUrl != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Nhận diện thành công! Đã tìm thấy thông tin bia Chăm'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
      });
      
      if (mounted) {
        _showErrorDialog('Lỗi khi upload ảnh: $e');
      }
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red),
            SizedBox(width: 8),
            Text('Lỗi'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tìm kiếm bằng ảnh (AI)'),
        backgroundColor: Colors.orange.shade700,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hướng dẫn
            Card(
              color: Colors.orange.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome, color: Colors.orange.shade700),
                        const SizedBox(width: 8),
                        Text(
                          'Nhận diện ảnh bằng AI',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.orange.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '1. Chụp hoặc chọn ảnh bia Chăm\n'
                      '2. AI tự động phân tích và nhận diện\n'
                      '3. Chọn kết quả phù hợp\n'
                      '4. Xem thông tin dịch thuật chi tiết',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Nút chọn ảnh
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isAnalyzing
                        ? null
                        : () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Chụp ảnh'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isAnalyzing
                        ? null
                        : () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Chọn từ thư viện'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Hiển thị ảnh đã chọn
            if (_selectedImage != null || _selectedXFile != null) ...[
              Card(
                elevation: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                      child: kIsWeb && _selectedXFile != null
                          ? FutureBuilder<Uint8List>(
                              future: _selectedXFile!.readAsBytes(),
                              builder: (context, snapshot) {
                                if (snapshot.hasData) {
                                  return Image.memory(
                                    snapshot.data!,
                                    height: 300,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  );
                                }
                                return const SizedBox(
                                  height: 300,
                                  child: Center(child: CircularProgressIndicator()),
                                );
                              },
                            )
                          : _selectedImage != null
                              ? Image.file(
                                  _selectedImage!,
                                  height: 300,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                )
                              : const SizedBox(
                                  height: 300,
                                  child: Center(child: Text('Không thể hiển thị ảnh')),
                                ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(Icons.image, color: Colors.grey.shade600),
                          const SizedBox(width: 8),
                          const Text(
                            'Ảnh đã chọn',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Hiển thị kết quả
            if (_foundInscription != null) ...[
              Card(
                elevation: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.orange.shade700, Colors.orange.shade500],
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            'Đã nhận diện thành công!',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade100,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'STT: ${_foundInscription!.stt}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange.shade700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _foundInscription!.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _foundInscription!.overview,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => InscriptionDetailScreen(
                                      inscription: _foundInscription!,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.translate),
                              label: const Text('Xem bản dịch chi tiết'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange.shade700,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.all(16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
