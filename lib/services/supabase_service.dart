import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/inscription_model.dart';

class SupabaseService {
  static const String INSCRIPTIONS_TABLE = 'inscriptions';
  static const String STORAGE_BUCKET = 'inscription-images';

  final SupabaseClient _supabase = Supabase.instance.client;

  // Upload ảnh lên Supabase Storage (hỗ trợ cả web và mobile)
  Future<String?> uploadImage(dynamic imageFile, String inscriptionId) async {
    try {
      final String fileName =
          '${inscriptionId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String filePath = '$inscriptionId/$fileName';

      // Lấy bytes từ file
      Uint8List bytes;
      
      if (imageFile is XFile) {
        // XFile từ image_picker - hoạt động cả web và mobile
        bytes = await imageFile.readAsBytes();
      } else if (imageFile is Uint8List) {
        // Trực tiếp bytes
        bytes = imageFile;
      } else if (!kIsWeb && imageFile is File) {
        // File object chỉ cho mobile
        bytes = await imageFile.readAsBytes();
      } else {
        throw Exception('Unsupported file type: ${imageFile.runtimeType}');
      }

      // Upload bytes thay vì File object
      await _supabase.storage
          .from(STORAGE_BUCKET)
          .uploadBinary(
            filePath,
            bytes,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: false,
              contentType: 'image/jpeg',
            ),
          );

      // Lấy public URL
      final String publicUrl = _supabase.storage
          .from(STORAGE_BUCKET)
          .getPublicUrl(filePath);

      return publicUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }

  // Lấy thông tin bia Chăm theo ID sau khi upload ảnh
  Future<InscriptionModel?> getInscriptionById(String id) async {
    try {
      final response = await _supabase
          .from(INSCRIPTIONS_TABLE)
          .select()
          .eq('stt', id)
          .single();

      return InscriptionModel.fromMap(response);
    } catch (e) {
      print('Error getting inscription: $e');
      return null;
    }
  }
  // Lấy thông tin bia Chăm theo tên file (dùng để tự động phát hiện)
  Future<InscriptionModel?> getInscriptionByFileName(String fileName) async {
    try {
      final response = await _supabase
          .from(INSCRIPTIONS_TABLE)
          .select()
          .eq('filename', fileName)  // PostgreSQL converts column names to lowercase
          .maybeSingle();

      if (response == null) {
        return null;
      }

      return InscriptionModel.fromMap(response);
    } catch (e) {
      print('Error getting inscription by fileName: $e');
      return null;
    }
  }

  // Lấy tất cả các bia Chăm (chỉ dùng để hiển thị danh sách chọn)
  Future<List<InscriptionModel>> getAllInscriptions() async {
    try {
      final response = await _supabase
          .from(INSCRIPTIONS_TABLE)
          .select()
          .order('stt');

      return (response as List)
          .map((item) => InscriptionModel.fromMap(item))
          .toList();
    } catch (e) {
      print('Error getting all inscriptions: $e');
      return [];
    }
  }
  // Cập nhật URL ảnh cho inscription
  Future<bool> updateInscriptionImageUrl(String id, String imageUrl) async {
    try {
      await _supabase
          .from(INSCRIPTIONS_TABLE)
          .update({'imageurl': imageUrl})  // Changed to lowercase
          .eq('stt', id);

      return true;
    } catch (e) {
      print('Error updating image URL: $e');
      return false;
    }
  }

  // Tìm kiếm inscription theo tên
  Future<List<InscriptionModel>> searchInscriptions(String query) async {
    try {
      final response = await _supabase
          .from(INSCRIPTIONS_TABLE)
          .select()
          .or('name.ilike.%$query%,overview.ilike.%$query%')
          .order('stt');

      return (response as List)
          .map((item) => InscriptionModel.fromMap(item))
          .toList();
    } catch (e) {
      print('Error searching inscriptions: $e');
      return [];
    }
  }

  // Xóa ảnh từ storage
  Future<bool> deleteImage(String filePath) async {
    try {
      await _supabase.storage.from(STORAGE_BUCKET).remove([filePath]);

      return true;
    } catch (e) {
      print('Error deleting image: $e');
      return false;
    }
  }

  // Insert inscription (dùng cho admin import)
  Future<bool> insertInscription(InscriptionModel inscription) async {
    try {
      await _supabase
          .from(INSCRIPTIONS_TABLE)
          .upsert(inscription.toMap())
          .eq('stt', inscription.stt);

      return true;
    } catch (e) {
      print('Error inserting inscription: $e');
      return false;
    }
  }
}
