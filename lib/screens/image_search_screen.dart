import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/image_search_service.dart';
import '../models/inscription_model.dart';
import '../utils/responsive_helper.dart';
import 'inscription_detail_screen.dart';

class ImageSearchScreen extends StatefulWidget {
  const ImageSearchScreen({super.key});

  @override
  State<ImageSearchScreen> createState() => _ImageSearchScreenState();
}

class _ImageSearchScreenState extends State<ImageSearchScreen> {
  final ImageSearchService _imageSearchService = ImageSearchService();
  File? _selectedImage;  // For mobile
  XFile? _selectedXFile;  // For web
  bool _isUploading = false;
  InscriptionModel? _foundInscription;
  String? _uploadedImageUrl;
  String? _detectedFileName;
  // Bước 1: Chọn ảnh TRƯỚC
  Future<void> _pickImage(ImageSource source) async {
    // Kiểm tra nếu web và chọn camera
    if (kIsWeb && source == ImageSource.camera) {
      // Hiển thị dialog thông báo
      final bool? shouldContinue = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.info_outline, color: Color(0xFF8B1538)),
              SizedBox(width: 8),
              Text('Chụp ảnh trên Web'),
            ],
          ),
          content: const Text(
            'Trình duyệt web sẽ yêu cầu quyền truy cập camera.\n\n'
            'Nếu camera không khả dụng, bạn có thể chọn ảnh từ thư viện thay thế.',
            style: TextStyle(height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Tiếp tục'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B1538),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );

      if (shouldContinue != true) return;
    }

    // Bước 1: Chọn/chụp ảnh trước
    Map<String, dynamic>? result;

    try {
      if (source == ImageSource.camera) {
        result = await _imageSearchService.pickImageFromCamera();
      } else {
        result = await _imageSearchService.pickImageFromGallery();
      }

      if (result == null) {
        // User đã hủy hoặc có lỗi
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Chưa chọn ảnh nào'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi khi chọn ảnh: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
      return;
    }    // Bước 2: Tự động extract filename từ ảnh
    String? detectedFileName = result['originalName'] as String?;
    
    // Clean filename: remove scaled_, image_picker prefix và extension
    if (detectedFileName != null && detectedFileName.isNotEmpty) {
      if (detectedFileName.startsWith('scaled_')) {
        detectedFileName = detectedFileName.substring(7);
      }
      if (detectedFileName.startsWith('image_picker')) {
        detectedFileName = detectedFileName.replaceFirst(RegExp(r'^image_picker_?\d*'), '');
      }
      detectedFileName = detectedFileName.replaceAll(
        RegExp(r'\.(jpg|jpeg|png|JPG|JPEG|PNG)$'),
        '',
      );
    }

    // Bước 3: Kiểm tra xem có cần nhập thủ công không
    bool needsManualInput = result['needsManualInput'] as bool? ?? false;
    
    // Kiểm tra nếu filename là số (temp file từ camera/gallery)
    bool isNumericFileName = detectedFileName != null && 
                            RegExp(r'^\d+$').hasMatch(detectedFileName);
    
    // Nếu filename rỗng, là số, hoặc không hợp lệ → yêu cầu nhập thủ công
    if (needsManualInput || 
        detectedFileName == null || 
        detectedFileName.isEmpty || 
        isNumericFileName) {
      final String? manualFileName = await _showFileNameInputDialog(
        suggestedName: isNumericFileName ? null : detectedFileName,
      );
      
      if (manualFileName == null || manualFileName.isEmpty) {
        return; // User hủy
      }
      
      detectedFileName = manualFileName;
    }// Lưu kết quả
    setState(() {
      _selectedXFile = result!['xfile'] as XFile?;
      _selectedImage = result['file'] as File?;
      _detectedFileName = detectedFileName;
      _foundInscription = null;
      _uploadedImageUrl = null;
    });

    // Bước 4: Upload và tìm thông tin
    await _uploadAndDetect();
  }  Future<String?> _showFileNameInputDialog({String? suggestedName}) async {
    final TextEditingController controller = TextEditingController(
      text: suggestedName ?? '',
    );

    return await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Nhập tên file ảnh'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                suggestedName != null && suggestedName.isNotEmpty
                    ? 'Tên file được phát hiện. Bạn có thể chỉnh sửa nếu cần:'
                    : 'Vui lòng nhập tên file bia Chăm (không cần .jpg):',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'Tên file',
                  hintText: 'Ví dụ: C0222_AG_2009-medium',
                  border: OutlineInputBorder(),
                  helperText: 'Nhập chính xác tên file trong database',
                ),
                autofocus: suggestedName == null || suggestedName.isEmpty,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb_outline, 
                          size: 16, 
                          color: Colors.blue.shade700,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Danh sách filename có sẵn:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• C0075_2_AG_2009-medium\n'
                      '• C0079_1_AG_2009-medium\n'
                      '• C0136_1_AG_2009-medium\n'
                      '• C0222_AG_2009-medium\n'
                      '• C0224_2_WS_2004-medium',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade700,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                Navigator.pop(context, text);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange.shade700,
              foregroundColor: Colors.white,
            ),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
  }

  Future<void> _uploadAndDetect() async {
    if ((_selectedImage == null && _selectedXFile == null) || _detectedFileName == null) return;

    setState(() {
      _isUploading = true;
    });

    try {
      // Sử dụng XFile cho web, File cho mobile
      final fileToUpload = _selectedXFile ?? _selectedImage;
      
      final result = await _imageSearchService.uploadImageAndAutoDetect(
        fileToUpload!,
        _detectedFileName!,
      );

      setState(() {
        _isUploading = false;
      });

      if (result != null) {
        if (result.containsKey('error')) {
          // Hiển thị lỗi
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(result['error']),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 5),
              ),
            );
          }
          // Reset để user có thể thử lại
          setState(() {
            _selectedImage = null;
            _detectedFileName = null;
          });
        } else {
          // Thành công
          setState(() {
            _foundInscription = result['inscription'];
            _uploadedImageUrl = result['imageUrl'];
          });

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Upload thành công! Đã tìm thấy thông tin bia Chăm',
                ),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Lỗi không xác định. Vui lòng thử lại!'),
              backgroundColor: Colors.red,
            ),
          );
        }
        setState(() {
          _selectedImage = null;
          _detectedFileName = null;
        });
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
        _selectedImage = null;
        _detectedFileName = null;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dịch ảnh Chữ Chăm',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: const Color(0xFF8B1538),
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF8B1538).withOpacity(0.05),
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header với icon
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF8B1538),
                      Color(0xFF5C0F26),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8B1538).withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4A574),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 15,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.search,
                        size: 42,
                        color: Color(0xFF8B1538),
                      ),
                    ),
                  const SizedBox(height: 12),
                  const Text(
                    'Tìm kiếm bằng ảnh',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Chụp hoặc chọn ảnh bia Chăm để dịch thuật',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Thông báo cho web user
            if (kIsWeb)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4A574).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFD4A574).withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: const Color(0xFF8B1538),
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Lưu ý: Chức năng camera có thể yêu cầu cấp quyền trên trình duyệt',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (kIsWeb) const SizedBox(height: 24),

            // Nút chọn ảnh với thiết kế đẹp
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.camera_alt,
                    label: 'Chụp ảnh',
                    onPressed: _isUploading
                        ? null
                        : () => _pickImage(ImageSource.camera),
                    isPrimary: true,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.photo_library,
                    label: 'Chọn từ thư viện',
                    onPressed: _isUploading
                        ? null
                        : () => _pickImage(ImageSource.gallery),
                    isPrimary: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            
            // Hiển thị ảnh đã chọn
            if (_selectedImage != null || _selectedXFile != null) ...[
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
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
                                return Container(
                                  height: 300,
                                  color: Colors.grey.shade200,
                                  child: const Center(
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Color(0xFF8B1538),
                                      ),
                                    ),
                                  ),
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
                              : Container(
                                  height: 300,
                                  color: Colors.grey.shade200,
                                  child: const Center(
                                    child: Text('Không thể hiển thị ảnh'),
                                  ),
                                ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD4A574).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.image,
                                  color: Color(0xFF8B1538),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Ảnh đã chọn',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Color(0xFF8B1538),
                                      ),
                                    ),
                                    if (_detectedFileName != null) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        _detectedFileName!,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ],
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
              const SizedBox(height: 32),
            ],

            // Hiển thị trạng thái upload
            if (_isUploading)
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Column(
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFF8B1538),
                      ),
                      strokeWidth: 3,
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Đang xử lý...',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF8B1538),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Đang upload ảnh và tải thông tin',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

            // Hiển thị kết quả
            if (_foundInscription != null) ...[
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8B1538).withOpacity(0.2),
                      blurRadius: 20,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF8B1538),
                            Color(0xFF5C0F26),
                          ],
                        ),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD4A574),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.check_circle,
                              color: Color(0xFF8B1538),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Tìm thấy kết quả!',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _foundInscription!.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF8B1538),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _foundInscription!.overview,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        InscriptionDetailScreen(
                                          inscription: _foundInscription!,
                                        ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF8B1538),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: const BorderSide(
                                    color: Color(0xFFD4A574),
                                    width: 2,
                                  ),
                                ),
                                elevation: 4,
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.article_outlined),
                                  SizedBox(width: 8),
                                  Text(
                                    'Xem chi tiết dịch thuật',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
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
          ], // End children của Column chính
        ), // End Column
        ), // End SingleChildScrollView
      ), // End Container (body)
    ); // End Scaffold
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    required bool isPrimary,
  }) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        gradient: isPrimary
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF8B1538),
                  Color(0xFF5C0F26),
                ],
              )
            : null,
        color: isPrimary ? null : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isPrimary
            ? Border.all(color: const Color(0xFFD4A574), width: 2)
            : Border.all(color: const Color(0xFF8B1538), width: 2),
        boxShadow: [
          BoxShadow(
            color: (isPrimary ? const Color(0xFF8B1538) : Colors.grey)
                .withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isPrimary
                        ? const Color(0xFFD4A574)
                        : const Color(0xFF8B1538).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 28,
                    color: isPrimary
                        ? const Color(0xFF8B1538)
                        : const Color(0xFF8B1538),
                  ),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isPrimary ? Colors.white : const Color(0xFF8B1538),
                      letterSpacing: 0.3,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
