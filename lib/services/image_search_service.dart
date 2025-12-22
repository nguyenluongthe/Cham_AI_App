import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'supabase_service.dart';
import '../models/inscription_model.dart';

class ImageSearchService {
  final ImagePicker _imagePicker = ImagePicker();
  final SupabaseService _supabaseService = SupabaseService();

  // Chụp ảnh từ camera
  Future<Map<String, dynamic>?> pickImageFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        preferredCameraDevice: CameraDevice.rear,
      );

      if (image != null) {
        return {
          'xfile': image, // Lưu XFile thay vì File
          'file': kIsWeb ? null : File(image.path), // File chỉ cho mobile
          'originalName': image.name,
          'needsManualInput': false, // Camera thường cần nhập tên
        };
      }
      return null;
    } catch (e) {
      print('Error picking image from camera: $e');
      // Throw error để screen có thể catch và hiển thị
      rethrow;
    }
  }

  // Chọn ảnh từ thư viện
  Future<Map<String, dynamic>?> pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        // Lấy tên file gốc - screen sẽ xử lý cleaning
        String fileName = image.name;

        // Chỉ đánh dấu cần input thủ công nếu tên file hoàn toàn trống hoặc là temp name
        bool needsManualInput =
            fileName.isEmpty || fileName.startsWith('image_picker_');

        return {
          'xfile': image, // Lưu XFile cho web
          'file': kIsWeb ? null : File(image.path), // File chỉ cho mobile
          'originalName': fileName,
          'needsManualInput': needsManualInput,
        };
      }
      return null;
    } catch (e) {
      print('Error picking image from gallery: $e');
      return null;
    }
  }

  // Upload ảnh và tự động tìm thông tin dựa vào tên file
  Future<Map<String, dynamic>?> uploadImageAndAutoDetect(
    dynamic imageFile, // Có thể là File hoặc XFile
    String originalFileName,
  ) async {
    try {
      // Lấy tên file từ originalFileName (tên gốc từ XFile)
      String fileName = originalFileName;

      // Xóa prefix scaled_ hoặc image_picker nếu có
      if (fileName.startsWith('scaled_')) {
        fileName = fileName.substring(7); // Remove 'scaled_' prefix
      }
      if (fileName.startsWith('image_picker')) {
        fileName = fileName.replaceFirst(RegExp(r'^image_picker_?\d*'), '');
      }

      // Xóa extension
      fileName = fileName.replaceAll(
        RegExp(r'\.(jpg|jpeg|png|JPG|JPEG|PNG)$'),
        '',
      );

      print('Processing image with original name: $originalFileName');
      print('Extracted fileName: $fileName');

      // Tìm inscription dựa vào tên file
      final inscription = await _supabaseService.getInscriptionByFileName(
        fileName,
      );

      if (inscription == null) {
        print('No inscription found for fileName: $fileName');
        return {
          'error':
              'Không tìm thấy thông tin bia Chăm phù hợp với tên file: $fileName\n\n'
                  'Lưu ý: Tên file phải trùng với dữ liệu trong CSV.\n'
                  'Ví dụ: C0222_AG_2009-medium',
        };
      }

      // Upload ảnh lên Supabase Storage với inscription ID
      final imageUrl = await _supabaseService.uploadImage(
        imageFile,
        inscription.stt,
      );

      if (imageUrl == null) {
        return {'error': 'Lỗi khi upload ảnh lên server'};
      }

      // Cập nhật URL ảnh vào database
      await _supabaseService.updateInscriptionImageUrl(
        inscription.stt,
        imageUrl,
      );

      return {
        'inscription': inscription,
        'imageUrl': imageUrl,
        'fileName': fileName,
      };
    } catch (e) {
      print('Error uploading image and auto detect: $e');
      return {'error': 'Lỗi: ${e.toString()}'};
    }
  }

  // Lấy tất cả inscriptions (cho demo AI)
  Future<List<InscriptionModel>> getAllInscriptions() async {
    return await _supabaseService.getAllInscriptions();
  }

  // Upload ảnh trực tiếp (cho demo AI)
  Future<String?> uploadImage(dynamic imageFile, String inscriptionId) async {
    return await _supabaseService.uploadImage(imageFile, inscriptionId);
  }
}
