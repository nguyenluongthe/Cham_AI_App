// Model cho từ điển chữ Champa
class DictionaryEntry {
  final String id;
  final String champaWord; // Chữ Champa
  final String latinTranscription; // Phiên âm Latin
  final String vietnameseMeaning; // Nghĩa tiếng Việt
  final String englishMeaning; // Nghĩa tiếng Anh (optional)
  final String wordType; // Loại từ: noun, verb, adjective, etc.
  final List<String> examples; // Ví dụ sử dụng
  final List<InscriptionUsage> usageInInscriptions; // Sử dụng trong các bia
  final String etymology; // Nguồn gốc từ
  final List<String> relatedWords; // Từ liên quan
  final int usageCount; // Số lần xuất hiện trong corpus

  DictionaryEntry({
    required this.id,
    required this.champaWord,
    required this.latinTranscription,
    required this.vietnameseMeaning,
    this.englishMeaning = '',
    this.wordType = '',
    this.examples = const [],
    this.usageInInscriptions = const [],
    this.etymology = '',
    this.relatedWords = const [],
    this.usageCount = 0,
  });

  factory DictionaryEntry.fromMap(Map<String, dynamic> map) {
    return DictionaryEntry(
      id: map['id'] ?? '',
      champaWord: map['champa_word'] ?? '',
      latinTranscription: map['latin_transcription'] ?? '',
      vietnameseMeaning: map['vietnamese_meaning'] ?? '',
      englishMeaning: map['english_meaning'] ?? '',
      wordType: map['word_type'] ?? '',
      examples: List<String>.from(map['examples'] ?? []),
      usageInInscriptions: (map['usage_in_inscriptions'] as List?)
              ?.map((e) => InscriptionUsage.fromMap(e))
              .toList() ??
          [],
      etymology: map['etymology'] ?? '',
      relatedWords: List<String>.from(map['related_words'] ?? []),
      usageCount: map['usage_count'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'champa_word': champaWord,
      'latin_transcription': latinTranscription,
      'vietnamese_meaning': vietnameseMeaning,
      'english_meaning': englishMeaning,
      'word_type': wordType,
      'examples': examples,
      'usage_in_inscriptions':
          usageInInscriptions.map((e) => e.toMap()).toList(),
      'etymology': etymology,
      'related_words': relatedWords,
      'usage_count': usageCount,
    };
  }
}

// Model cho thông tin sử dụng trong bia
class InscriptionUsage {
  final String inscriptionId; // ID của bia
  final String inscriptionName; // Tên bia
  final String context; // Ngữ cảnh sử dụng
  final String fullText; // Toàn bộ câu/đoạn
  final int lineNumber; // Dòng số mấy trong bia

  InscriptionUsage({
    required this.inscriptionId,
    required this.inscriptionName,
    required this.context,
    required this.fullText,
    this.lineNumber = 0,
  });

  factory InscriptionUsage.fromMap(Map<String, dynamic> map) {
    return InscriptionUsage(
      inscriptionId: map['inscription_id'] ?? '',
      inscriptionName: map['inscription_name'] ?? '',
      context: map['context'] ?? '',
      fullText: map['full_text'] ?? '',
      lineNumber: map['line_number'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'inscription_id': inscriptionId,
      'inscription_name': inscriptionName,
      'context': context,
      'full_text': fullText,
      'line_number': lineNumber,
    };
  }
}

// Model cho lịch sử tra cứu
class SearchHistory {
  final String id;
  final String searchTerm;
  final DateTime searchTime;
  final String searchType; // 'latin', 'vietnamese', 'champa'

  SearchHistory({
    required this.id,
    required this.searchTerm,
    required this.searchTime,
    required this.searchType,
  });

  factory SearchHistory.fromMap(Map<String, dynamic> map) {
    return SearchHistory(
      id: map['id'] ?? '',
      searchTerm: map['search_term'] ?? '',
      searchTime: DateTime.parse(map['search_time']),
      searchType: map['search_type'] ?? 'latin',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'search_term': searchTerm,
      'search_time': searchTime.toIso8601String(),
      'search_type': searchType,
    };
  }
}
