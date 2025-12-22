import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:csv/csv.dart';
import '../models/inscription_model.dart';

class CsvService {
  static const String _csvPath = 'assets/data/datacham_supabase.csv';

  /// Đọc tất cả dữ liệu bia từ file CSV
  Future<List<InscriptionModel>> getAllInscriptionsFromCsv() async {
    try {
      print('📖 Đang đọc file CSV từ: $_csvPath');
      
      // Đọc file CSV từ assets
      final csvString = await rootBundle.loadString(_csvPath);
      print('✅ Đã đọc được file CSV, độ dài: ${csvString.length} ký tự');
      
      // Parse CSV
      final List<List<dynamic>> csvTable = const CsvToListConverter().convert(
        csvString,
        eol: '\n',
        fieldDelimiter: ',',
      );

      // Bỏ qua header (dòng đầu tiên)
      if (csvTable.isEmpty || csvTable.length < 2) {
        print('⚠️ File CSV trống hoặc không có dữ liệu');
        return [];
      }

      print('📊 Tìm thấy ${csvTable.length - 1} dòng dữ liệu (bỏ qua header)');
      final List<InscriptionModel> inscriptions = [];

      // Đọc từng dòng (bắt đầu từ index 1 để bỏ qua header)
      for (int i = 1; i < csvTable.length; i++) {
        final row = csvTable[i];
        
        // Kiểm tra dòng có đủ dữ liệu không
        if (row.length < 7) continue;

        try {
          final inscription = InscriptionModel(
            stt: row[0].toString(), // stt làm string
            fileName: row[1]?.toString() ?? '',
            name: row[2]?.toString() ?? '',
            overview: row[3]?.toString() ?? '',
            history: row[4]?.toString() ?? '',
            latinText: row[5]?.toString() ?? '',
            englishText: row[6]?.toString() ?? '',
            imageUrl: '', // CSV không có imageUrl, để trống
          );

          inscriptions.add(inscription);
        } catch (e) {
          print('Error parsing row $i: $e');
          continue;
        }
      }

      print('✅ Đã parse thành công ${inscriptions.length} bia');
      return inscriptions;
    } catch (e) {
      print('❌ Error loading CSV: $e');
      throw Exception('Không thể đọc file dữ liệu: $e');
    }
  }

  /// Tìm bia theo STT
  Future<InscriptionModel?> getInscriptionBySTT(String stt) async {
    final inscriptions = await getAllInscriptionsFromCsv();
    try {
      return inscriptions.firstWhere((i) => i.stt == stt);
    } catch (e) {
      return null;
    }
  }

  /// Tìm bia theo tên file
  Future<InscriptionModel?> getInscriptionByFileName(String fileName) async {
    final inscriptions = await getAllInscriptionsFromCsv();
    try {
      return inscriptions.firstWhere(
        (i) => i.fileName.toLowerCase().contains(fileName.toLowerCase()),
      );
    } catch (e) {
      return null;
    }
  }

  /// Tìm kiếm bia theo từ khóa
  Future<List<InscriptionModel>> searchInscriptions(String query) async {
    if (query.isEmpty) {
      return getAllInscriptionsFromCsv();
    }

    final inscriptions = await getAllInscriptionsFromCsv();
    final lowerQuery = query.toLowerCase();

    return inscriptions.where((inscription) {
      return inscription.name.toLowerCase().contains(lowerQuery) ||
          inscription.fileName.toLowerCase().contains(lowerQuery) ||
          inscription.overview.toLowerCase().contains(lowerQuery) ||
          inscription.history.toLowerCase().contains(lowerQuery) ||
          inscription.latinText.toLowerCase().contains(lowerQuery) ||
          inscription.englishText.toLowerCase().contains(lowerQuery);
    }).toList();
  }
}
