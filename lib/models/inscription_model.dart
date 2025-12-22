// Model cho dữ liệu bia Chăm
class InscriptionModel {
  final String stt;
  final String fileName;
  final String name;
  final String overview;
  final String history;
  final String latinText;
  final String englishText;
  String? imageUrl;
  final double? latitude;
  final double? longitude;
  final String? location;

  InscriptionModel({
    required this.stt,
    required this.fileName,
    required this.name,
    required this.overview,
    required this.history,
    required this.latinText,
    required this.englishText,
    this.imageUrl,
    this.latitude,
    this.longitude,
    this.location,
  });

  // Tạo từ CSV row
  factory InscriptionModel.fromCsvRow(List<dynamic> row) {
    return InscriptionModel(
      stt: row[0]?.toString() ?? '',
      fileName: row[1]?.toString() ?? '',
      name: row[2]?.toString() ?? '',
      overview: row[3]?.toString() ?? '',
      history: row[4]?.toString() ?? '',
      latinText: row[5]?.toString() ?? '',
      englishText: row[6]?.toString() ?? '',
      latitude: row.length > 7 && row[7] != null ? double.tryParse(row[7].toString()) : null,
      longitude: row.length > 8 && row[8] != null ? double.tryParse(row[8].toString()) : null,
      location: row.length > 9 ? row[9]?.toString() : null,
    );
  }  // Chuyển đổi thành Map để lưu vào Supabase
  Map<String, dynamic> toMap() {
    return {
      'stt': stt,
      'filename': fileName,  // Map to lowercase 'filename' for PostgreSQL
      'name': name,
      'overview': overview,
      'history': history,
      'latintext': latinText,  // Map to lowercase for PostgreSQL
      'englishtext': englishText,  // Map to lowercase for PostgreSQL
      'imageurl': imageUrl,  // Map to lowercase for PostgreSQL
      'latitude': latitude,
      'longitude': longitude,
      'location': location,
    };
  }

  // Tạo từ Supabase/Firestore document
  factory InscriptionModel.fromMap(Map<String, dynamic> map) {
    return InscriptionModel(
      stt: map['stt'] ?? '',
      fileName: map['filename'] ?? map['fileName'] ?? '',  // Support both lowercase and camelCase
      name: map['name'] ?? '',
      overview: map['overview'] ?? '',
      history: map['history'] ?? '',
      latinText: map['latintext'] ?? map['latinText'] ?? '',  // Support both
      englishText: map['englishtext'] ?? map['englishText'] ?? '',  // Support both
      imageUrl: map['imageurl'] ?? map['imageUrl'],  // Support both
      latitude: map['latitude'],
      longitude: map['longitude'],
      location: map['location'],
    );
  }

  InscriptionModel copyWith({
    String? stt,
    String? fileName,
    String? name,
    String? overview,
    String? history,
    String? latinText,
    String? englishText,
    String? imageUrl,
  }) {
    return InscriptionModel(
      stt: stt ?? this.stt,
      fileName: fileName ?? this.fileName,
      name: name ?? this.name,
      overview: overview ?? this.overview,
      history: history ?? this.history,
      latinText: latinText ?? this.latinText,
      englishText: englishText ?? this.englishText,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
