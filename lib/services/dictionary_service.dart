import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:csv/csv.dart';
import 'dart:convert';
import '../models/dictionary_entry_model.dart';

class DictionaryService {
  static const String _dictionaryPath = 'assets/data/dictionary.csv';
  static List<DictionaryEntry>? _cachedDictionary;

  // Load từ điển từ file CSV
  Future<List<DictionaryEntry>> _loadDictionaryFromCSV() async {
    if (_cachedDictionary != null) {
      return _cachedDictionary!;
    }

    try {
      print('📖 Đang đọc từ điển từ: $_dictionaryPath');
      
      final csvString = await rootBundle.loadString(_dictionaryPath);
      print('✅ Đã đọc được file từ điển, độ dài: ${csvString.length} ký tự');
      
      final List<List<dynamic>> csvTable = const CsvToListConverter().convert(
        csvString,
        eol: '\n',
        fieldDelimiter: ',',
      );

      if (csvTable.isEmpty || csvTable.length < 2) {
        print('⚠️ File từ điển trống hoặc không có dữ liệu');
        return _getFallbackDictionary();
      }

      print('📊 Tìm thấy ${csvTable.length - 1} từ trong từ điển');
      final List<DictionaryEntry> dictionary = [];

      for (int i = 1; i < csvTable.length; i++) {
        final row = csvTable[i];
        if (row.length < 9) continue;

        try {
          final examples = row[5]?.toString().split('|') ?? [];
          final relatedWords = row[7]?.toString().split(';') ?? [];
          
          final entry = DictionaryEntry(
            id: i.toString(),
            champaWord: row[0]?.toString() ?? '',
            latinTranscription: row[1]?.toString() ?? '',
            vietnameseMeaning: row[2]?.toString() ?? '',
            englishMeaning: row[3]?.toString() ?? '',
            wordType: row[4]?.toString() ?? '',
            examples: examples,
            etymology: row[6]?.toString() ?? '',
            relatedWords: relatedWords,
            usageCount: int.tryParse(row[8]?.toString() ?? '0') ?? 0,
          );

          dictionary.add(entry);
        } catch (e) {
          print('⚠️ Lỗi parse dòng $i: $e');
          continue;
        }
      }

      print('✅ Đã load thành công ${dictionary.length} từ');
      _cachedDictionary = dictionary;
      return dictionary;
    } catch (e) {
      print('❌ Lỗi load từ điển: $e');
      return _getFallbackDictionary();
    }
  }

  // Dữ liệu dự phòng nếu không load được CSV
  List<DictionaryEntry> _getFallbackDictionary() {
    return [
    DictionaryEntry(
      id: '1',
      champaWord: 'po ku',
      latinTranscription: 'po ku',
      vietnameseMeaning: 'Vua, đức vua',
      englishMeaning: 'King, His Majesty',
      wordType: 'noun',
      examples: [
        'Y.P.K. vijaya śrī harivarmmadeva',
        'Y.P.K. śrī jaya īśānabhadreśvara',
      ],
      etymology: 'Từ tiếng Chăm cổ, chỉ người cầm quyền tối cao',
      relatedWords: ['yāṅ', 'vijaya', 'rāja'],
      usageCount: 42,
      usageInInscriptions: [
        InscriptionUsage(
          inscriptionId: '1',
          inscriptionName: 'C. 75 Block at Mỹ Sơn',
          context: 'Đề cập đến vua Harivarmadeva',
          fullText: 'yāṅ· po ku vijaya śrī harivarmmadeva',
          lineNumber: 2,
        ),
      ],
    ),
    DictionaryEntry(
      id: '2',
      champaWord: 'śakarāja',
      latinTranscription: 'śakarāja',
      vietnameseMeaning: 'Vua Śaka, kỷ nguyên Śaka',
      englishMeaning: 'Śaka king, Śaka era',
      wordType: 'noun',
      examples: [
        'di śakarāja 913',
        'śakarāja 1050',
      ],
      etymology: 'Từ tiếng Phạn, chỉ hệ thống niên đại của Ấn Độ',
      relatedWords: ['kāla', 'saṃvat'],
      usageCount: 85,
    ),
    DictionaryEntry(
      id: '3',
      champaWord: 'yāṅ',
      latinTranscription: 'yāṅ',
      vietnameseMeaning: 'Ngài, đấng (tôn xưng)',
      englishMeaning: 'Lord, honorific title',
      wordType: 'particle',
      examples: [
        'yāṅ· po ku',
        'yāṅ· śrī',
      ],
      etymology: 'Tiếp đầu ngữ tôn kính trong tiếng Chăm',
      relatedWords: ['po ku', 'śrī'],
      usageCount: 156,
    ),
    DictionaryEntry(
      id: '4',
      champaWord: 'vijaya',
      latinTranscription: 'vijaya',
      vietnameseMeaning: 'Chiến thắng, thắng lợi',
      englishMeaning: 'Victory, victorious',
      wordType: 'noun/adjective',
      examples: [
        'po ku vijaya',
        'śrī vijaya',
      ],
      etymology: 'Từ tiếng Phạn, thường dùng trong tên vua',
      relatedWords: ['jaya', 'śrī'],
      usageCount: 67,
    ),
    DictionaryEntry(
      id: '5',
      champaWord: 'śrī',
      latinTranscription: 'śrī',
      vietnameseMeaning: 'Thịnh vượng, tôn kính',
      englishMeaning: 'Prosperity, honorific prefix',
      wordType: 'particle',
      examples: [
        'śrī harivarmmadeva',
        'śrī jaya īśānabhadreśvara',
      ],
      etymology: 'Tiếp đầu ngữ tôn kính từ tiếng Phạn',
      relatedWords: ['yāṅ', 'vijaya'],
      usageCount: 203,
    ),
    DictionaryEntry(
      id: '6',
      champaWord: 'kāla',
      latinTranscription: 'kāla',
      vietnameseMeaning: 'Thời gian, thời điểm',
      englishMeaning: 'Time, moment',
      wordType: 'noun',
      examples: [
        'kāla yāṅ· po ku',
      ],
      etymology: 'Từ tiếng Phạn chỉ thời gian',
      relatedWords: ['śakarāja', 'vulān'],
      usageCount: 45,
    ),
    DictionaryEntry(
      id: '7',
      champaWord: 'vulān',
      latinTranscription: 'vulān',
      vietnameseMeaning: 'Tháng',
      englishMeaning: 'Month',
      wordType: 'noun',
      examples: [
        'vulān· 4',
        'di vulān· 10',
      ],
      etymology: 'Từ tiếng Chăm cổ chỉ tháng',
      relatedWords: ['kāla', 'huriy'],
      usageCount: 78,
    ),
    DictionaryEntry(
      id: '8',
      champaWord: 'karaṇa',
      latinTranscription: 'karaṇa',
      vietnameseMeaning: 'Làm, tạo dựng, thiết lập',
      englishMeaning: 'To make, to establish',
      wordType: 'verb',
      examples: [
        'karaṇa kīrtti yaśa',
      ],
      etymology: 'Từ tiếng Phạn, động từ chỉ hành động tạo dựng',
      relatedWords: ['punaḥ', 'sthāpita'],
      usageCount: 34,
    ),
    DictionaryEntry(
      id: '9',
      champaWord: 'kīrtti',
      latinTranscription: 'kīrtti',
      vietnameseMeaning: 'Danh tiếng, thanh danh',
      englishMeaning: 'Fame, glory',
      wordType: 'noun',
      examples: [
        'karaṇa kīrtti yaśa',
      ],
      etymology: 'Từ tiếng Phạn chỉ danh tiếng',
      relatedWords: ['yaśa', 'vijaya'],
      usageCount: 29,
    ),
    DictionaryEntry(
      id: '10',
      champaWord: 'yaśa',
      latinTranscription: 'yaśa',
      vietnameseMeaning: 'Vinh quang, vinh dự',
      englishMeaning: 'Glory, honor',
      wordType: 'noun',
      examples: [
        'karaṇa kīrtti yaśa',
      ],
      etymology: 'Từ tiếng Phạn chỉ vinh quang',
      relatedWords: ['kīrtti', 'śrī'],
      usageCount: 31,
    ),
  ];
  }

  // Tìm kiếm từ theo Latin transcription
  Future<List<DictionaryEntry>> searchByLatin(String query) async {
    final dictionary = await _loadDictionaryFromCSV();
    if (query.isEmpty) return [];
    
    final lowerQuery = query.toLowerCase();
    return dictionary.where((entry) {
      return entry.latinTranscription.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  // Tìm kiếm từ theo nghĩa tiếng Việt
  Future<List<DictionaryEntry>> searchByVietnamese(String query) async {
    final dictionary = await _loadDictionaryFromCSV();
    if (query.isEmpty) return [];
    
    final lowerQuery = query.toLowerCase();
    return dictionary.where((entry) {
      return entry.vietnameseMeaning.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  // Tìm kiếm từ theo chữ Champa
  Future<List<DictionaryEntry>> searchByChampa(String query) async {
    final dictionary = await _loadDictionaryFromCSV();
    if (query.isEmpty) return [];
    
    final lowerQuery = query.toLowerCase();
    return dictionary.where((entry) {
      return entry.champaWord.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  // Tìm kiếm tổng hợp (tất cả các trường)
  Future<List<DictionaryEntry>> searchAll(String query) async {
    final dictionary = await _loadDictionaryFromCSV();
    if (query.isEmpty) return dictionary;
    
    final lowerQuery = query.toLowerCase();
    return dictionary.where((entry) {
      return entry.champaWord.toLowerCase().contains(lowerQuery) ||
          entry.latinTranscription.toLowerCase().contains(lowerQuery) ||
          entry.vietnameseMeaning.toLowerCase().contains(lowerQuery) ||
          entry.englishMeaning.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  // Lấy chi tiết một từ
  Future<DictionaryEntry?> getEntryById(String id) async {
    final dictionary = await _loadDictionaryFromCSV();
    try {
      return dictionary.firstWhere((entry) => entry.id == id);
    } catch (e) {
      return null;
    }
  }

  // Lấy từ phổ biến nhất
  Future<List<DictionaryEntry>> getMostUsedWords({int limit = 10}) async {
    final dictionary = await _loadDictionaryFromCSV();
    final sorted = List<DictionaryEntry>.from(dictionary);
    sorted.sort((a, b) => b.usageCount.compareTo(a.usageCount));
    return sorted.take(limit).toList();
  }

  // Lấy từ liên quan
  Future<List<DictionaryEntry>> getRelatedWords(String entryId) async {
    final dictionary = await _loadDictionaryFromCSV();
    final entry = await getEntryById(entryId);
    if (entry == null) return [];
    
    return dictionary.where((e) {
      return entry.relatedWords.any((word) => 
        e.latinTranscription.toLowerCase().contains(word.toLowerCase()) ||
        e.champaWord.toLowerCase().contains(word.toLowerCase())
      );
    }).toList();
  }

  // Lưu lịch sử tìm kiếm
  Future<void> saveSearchHistory(String term, String type) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getSearchHistory();
    
    final newEntry = SearchHistory(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      searchTerm: term,
      searchTime: DateTime.now(),
      searchType: type,
    );
    
    history.insert(0, newEntry);
    
    // Giữ tối đa 50 mục lịch sử
    if (history.length > 50) {
      history.removeRange(50, history.length);
    }
    
    final jsonList = history.map((e) => jsonEncode(e.toMap())).toList();
    await prefs.setStringList('search_history', jsonList);
  }

  // Lấy lịch sử tìm kiếm
  Future<List<SearchHistory>> getSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList('search_history') ?? [];
    
    return jsonList.map((json) {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return SearchHistory.fromMap(map);
    }).toList();
  }

  // Xóa lịch sử tìm kiếm
  Future<void> clearSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('search_history');
  }
}
