import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/services.dart';
import 'package:csv/csv.dart';
import '../models/inscription_model.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Collection name
  static const String INSCRIPTIONS_COLLECTION = 'inscriptions';
  // Upload ảnh lên Firebase Storage
  Future<String?> uploadImage(String fileName) async {
    try {
      // Kiểm tra xem file đã tồn tại trên Firebase Storage chưa
      try {
        final ref = _storage.ref().child('inscriptions/$fileName.jpg');
        final url = await ref.getDownloadURL();
        print('Image already exists: $fileName');
        return url;
      } catch (e) {
        // File chưa tồn tại, tiếp tục upload
      }

      // Đọc ảnh từ assets
      final ByteData data = await rootBundle.load(
        'assets/images/$fileName.jpg',
      );
      final List<int> bytes = data.buffer.asUint8List();

      // Upload lên Firebase Storage
      final ref = _storage.ref().child('inscriptions/$fileName.jpg');
      await ref.putData(
        Uint8List.fromList(bytes),
        SettableMetadata(contentType: 'image/jpeg'),
      );

      // Lấy URL download
      final url = await ref.getDownloadURL();
      print('Uploaded image: $fileName');
      return url;
    } catch (e) {
      print('Error uploading image $fileName: $e');
      return null;
    }
  }

  // Load dữ liệu từ CSV và upload lên Firestore
  Future<void> loadDataFromCSV() async {
    try {
      // Đọc file CSV từ assets
      final String csvString = await rootBundle.loadString(
        'assets/data/datacham.csv',
      );

      // Parse CSV
      final List<List<dynamic>> rows = const CsvToListConverter().convert(
        csvString,
        shouldParseNumbers: false,
      );

      // Bỏ qua header row
      final dataRows = rows.skip(1);

      // Batch write để tối ưu performance
      WriteBatch batch = _firestore.batch();
      int count = 0;      for (var row in dataRows) {
        // Bỏ qua row trống
        if (row.isEmpty || row[0].toString().trim().isEmpty) continue;

        final inscription = InscriptionModel.fromCsvRow(row);

        // Không upload ảnh ngay, chỉ lưu dữ liệu text
        // Ảnh sẽ được upload sau qua nút "Upload ảnh lên Firebase"
        
        // Thêm vào batch
        final docRef = _firestore
            .collection(INSCRIPTIONS_COLLECTION)
            .doc(inscription.stt);
        batch.set(docRef, inscription.toMap());

        count++;
        
        // Log progress
        if (count % 10 == 0) {
          print('Loaded $count inscriptions...');
        }

        // Firebase giới hạn 500 operations per batch
        if (count >= 500) {
          await batch.commit();
          batch = _firestore.batch();
          count = 0;
        }
      }

      // Commit batch cuối cùng
      if (count > 0) {
        await batch.commit();
      }

      print('Data loaded successfully!');
    } catch (e) {
      print('Error loading data: $e');
      rethrow;
    }
  }

  // Lấy tất cả inscriptions
  Stream<List<InscriptionModel>> getAllInscriptions() {
    return _firestore
        .collection(INSCRIPTIONS_COLLECTION)
        .orderBy('stt')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => InscriptionModel.fromMap(doc.data()))
              .toList(),
        );
  }

  // Lấy một inscription theo STT
  Future<InscriptionModel?> getInscriptionBySTT(String stt) async {
    try {
      final doc = await _firestore
          .collection(INSCRIPTIONS_COLLECTION)
          .doc(stt)
          .get();

      if (doc.exists) {
        return InscriptionModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      print('Error getting inscription: $e');
      return null;
    }
  }

  // Tìm kiếm inscriptions
  Future<List<InscriptionModel>> searchInscriptions(String query) async {
    try {
      final snapshot = await _firestore
          .collection(INSCRIPTIONS_COLLECTION)
          .get();

      final inscriptions = snapshot.docs
          .map((doc) => InscriptionModel.fromMap(doc.data()))
          .where(
            (inscription) =>
                inscription.name.toLowerCase().contains(query.toLowerCase()) ||
                inscription.fileName.toLowerCase().contains(
                  query.toLowerCase(),
                ) ||
                inscription.overview.toLowerCase().contains(
                  query.toLowerCase(),
                ),
          )
          .toList();

      return inscriptions;
    } catch (e) {
      print('Error searching inscriptions: $e');
      return [];
    }
  }

  // Kiểm tra xem đã có dữ liệu trong Firestore chưa
  Future<bool> hasData() async {
    try {
      final snapshot = await _firestore
          .collection(INSCRIPTIONS_COLLECTION)
          .limit(1)
          .get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('Error checking data: $e');
      return false;
    }
  }

  // Upload tất cả ảnh lên Firebase Storage
  Future<void> uploadAllImages({
    Function(int current, int total)? onProgress,
  }) async {
    try {
      // Lấy tất cả inscriptions
      final snapshot = await _firestore
          .collection(INSCRIPTIONS_COLLECTION)
          .get();

      final inscriptions = snapshot.docs;
      final total = inscriptions.length;
      int current = 0;

      for (var doc in inscriptions) {
        current++;
        if (onProgress != null) {
          onProgress(current, total);
        }

        final data = doc.data();
        final fileName = data['fileName'] as String?;

        if (fileName != null && fileName.isNotEmpty) {
          // Upload ảnh
          final imageUrl = await uploadImage(fileName);

          if (imageUrl != null) {
            // Cập nhật URL vào Firestore
            await doc.reference.update({'imageUrl': imageUrl});
            print('Updated imageUrl for ${doc.id}');
          }
        }
      }

      print('All images uploaded successfully!');
    } catch (e) {
      print('Error uploading all images: $e');
      rethrow;
    }
  }
}
