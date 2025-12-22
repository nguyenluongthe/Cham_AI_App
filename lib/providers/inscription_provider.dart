import 'package:flutter/material.dart';
import '../models/inscription_model.dart';
import '../services/csv_service.dart';

class InscriptionProvider extends ChangeNotifier {
  final CsvService _csvService = CsvService();

  List<InscriptionModel> _inscriptions = [];
  List<InscriptionModel> _filteredInscriptions = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String? _error;

  List<InscriptionModel> get inscriptions => _filteredInscriptions;
  List<InscriptionModel> get allInscriptions => _inscriptions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery; 
  
  // Load dữ liệu từ CSV
  Future<void> loadInscriptions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final inscriptions = await _csvService.getAllInscriptionsFromCsv();
      _inscriptions = inscriptions;
      _applyFilter();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('Error loading inscriptions: $e');
      _error = 'Lỗi tải dữ liệu: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Tìm kiếm
  void search(String query) {
    _searchQuery = query;
    _applyFilter();
    notifyListeners();
  }

  // Áp dụng filter
  void _applyFilter() {
    if (_searchQuery.isEmpty) {
      _filteredInscriptions = List.from(_inscriptions);
    } else {
      _filteredInscriptions = _inscriptions.where((inscription) {
        return inscription.name.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            ) ||
            inscription.fileName.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            ) ||
            inscription.overview.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            ) ||
            inscription.history.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            );
      }).toList();
    }
  }

  // Reset search
  void clearSearch() {
    _searchQuery = '';
    _applyFilter();
    notifyListeners();
  }

  // Refresh dữ liệu
  Future<void> refresh() async {
    await loadInscriptions();
  }
}
