import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:csv/csv.dart';
import '../services/supabase_service.dart';
import '../models/inscription_model.dart';

class AdminImportScreen extends StatefulWidget {
  const AdminImportScreen({super.key});

  @override
  State<AdminImportScreen> createState() => _AdminImportScreenState();
}

class _AdminImportScreenState extends State<AdminImportScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  bool _isImporting = false;
  int _totalRecords = 0;
  int _importedRecords = 0;
  String _statusMessage = '';
  final List<String> _logs = [];

  Future<void> _importFromCSV() async {
    setState(() {
      _isImporting = true;
      _totalRecords = 0;
      _importedRecords = 0;
      _statusMessage = 'Đang đọc file CSV...';
      _logs.clear();
    });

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
      final dataRows = rows.skip(1).toList();
      _totalRecords = dataRows.length;

      _addLog('Tìm thấy $_totalRecords bản ghi trong CSV');

      setState(() {
        _statusMessage = 'Đang import dữ liệu...';
      });

      // Import từng record
      for (var row in dataRows) {
        if (row.isEmpty || row[0].toString().trim().isEmpty) {
          _addLog('Bỏ qua dòng trống');
          continue;
        }
        try {
          final inscription = InscriptionModel.fromCsvRow(row);

          // Insert vào Supabase thông qua service method
          await _insertInscription(inscription);

          _importedRecords++;

          if (_importedRecords % 10 == 0) {
            _addLog('Đã import $_importedRecords/$_totalRecords bản ghi');
            setState(() {
              _statusMessage = 'Đã import $_importedRecords/$_totalRecords';
            });
          }
        } catch (e) {
          _addLog('Lỗi import STT ${row[0]}: $e');
        }
      }

      setState(() {
        _isImporting = false;
        _statusMessage =
            'Hoàn thành! Import $_importedRecords/$_totalRecords bản ghi';
      });

      _addLog('✅ Import thành công!');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Import thành công $_importedRecords bản ghi!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isImporting = false;
        _statusMessage = 'Lỗi: $e';
      });
      _addLog('❌ Lỗi: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi import: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _addLog(String message) {
    setState(() {
      _logs.insert(
        0,
        '${DateTime.now().toString().substring(11, 19)} - $message',
      );
      if (_logs.length > 50) {
        _logs.removeLast();
      }
    });
  }

  Future<void> _insertInscription(InscriptionModel inscription) async {
    await _supabaseService.insertInscription(inscription);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin - Import dữ liệu'),
        backgroundColor: Colors.orange.shade700,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hướng dẫn
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue.shade700),
                        const SizedBox(width: 8),
                        Text(
                          'Hướng dẫn Import',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '1. Đảm bảo đã chạy SQL setup trên Supabase\n'
                      '2. File datacham.csv phải nằm trong assets/data/\n'
                      '3. Click nút Import để bắt đầu\n'
                      '4. Đợi quá trình hoàn tất',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Nút Import
            ElevatedButton.icon(
              onPressed: _isImporting ? null : _importFromCSV,
              icon: _isImporting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.upload_file),
              label: Text(_isImporting ? 'Đang import...' : 'Import từ CSV'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 24),

            // Trạng thái
            if (_statusMessage.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Trạng thái:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(_statusMessage),
                      if (_isImporting && _totalRecords > 0) ...[
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: _importedRecords / _totalRecords,
                          backgroundColor: Colors.grey.shade200,
                          color: Colors.orange.shade700,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${(_importedRecords / _totalRecords * 100).toStringAsFixed(1)}%',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 16),

            // Logs
            if (_logs.isNotEmpty) ...[
              Text(
                'Logs:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Card(
                  child: ListView.builder(
                    itemCount: _logs.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        child: Text(
                          _logs[index],
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'monospace',
                            color: _logs[index].contains('❌')
                                ? Colors.red
                                : _logs[index].contains('✅')
                                ? Colors.green
                                : Colors.black87,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
