import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/dictionary_service.dart';
import '../models/dictionary_entry_model.dart';

class TextTranslatorScreen extends StatefulWidget {
  const TextTranslatorScreen({super.key});

  @override
  State<TextTranslatorScreen> createState() => _TextTranslatorScreenState();
}

class _TextTranslatorScreenState extends State<TextTranslatorScreen> {
  final TextEditingController _sourceController = TextEditingController();
  final TextEditingController _targetController = TextEditingController();
  final DictionaryService _dictionaryService = DictionaryService();
  
  String _sourceLanguage = 'Tiếng Việt';
  String _targetLanguage = 'Chữ Champa';
  bool _isTranslating = false;
  
  final List<String> _languages = [
    'Tiếng Việt',
    'Chữ Champa',
    'Latin (Champa)',
    'Tiếng Anh',
  ];

  void _swapLanguages() {
    setState(() {
      final temp = _sourceLanguage;
      _sourceLanguage = _targetLanguage;
      _targetLanguage = temp;
      
      final tempText = _sourceController.text;
      _sourceController.text = _targetController.text;
      _targetController.text = tempText;
    });
    
    if (_sourceController.text.isNotEmpty) {
      _translateText();
    }
  }

  Future<void> _translateText() async {
    final query = _sourceController.text.trim();
    if (query.isEmpty) {
      setState(() {
        _targetController.text = '';
      });
      return;
    }

    setState(() {
      _isTranslating = true;
    });

    try {
      List<DictionaryEntry> results = [];

      // Dịch từ Tiếng Việt sang Chữ Champa
      if (_sourceLanguage == 'Tiếng Việt' && _targetLanguage == 'Chữ Champa') {
        results = await _dictionaryService.searchByVietnamese(query);
        if (results.isNotEmpty) {
          final translations = results.map((e) => '${e.champaWord} (${e.latinTranscription})').join('\n');
          setState(() {
            _targetController.text = translations;
          });
        } else {
          setState(() {
            _targetController.text = 'Không tìm thấy từ phù hợp';
          });
        }
      }
      // Dịch từ Tiếng Việt sang Latin
      else if (_sourceLanguage == 'Tiếng Việt' && _targetLanguage == 'Latin (Champa)') {
        results = await _dictionaryService.searchByVietnamese(query);
        if (results.isNotEmpty) {
          final translations = results.map((e) => e.latinTranscription).join('\n');
          setState(() {
            _targetController.text = translations;
          });
        } else {
          setState(() {
            _targetController.text = 'Không tìm thấy từ phù hợp';
          });
        }
      }
      // Dịch từ Chữ Champa sang Tiếng Việt
      else if (_sourceLanguage == 'Chữ Champa' && _targetLanguage == 'Tiếng Việt') {
        results = await _dictionaryService.searchByChampa(query);
        if (results.isNotEmpty) {
          final translations = results.map((e) => '${e.vietnameseMeaning}\n(${e.latinTranscription})').join('\n\n');
          setState(() {
            _targetController.text = translations;
          });
        } else {
          setState(() {
            _targetController.text = 'Không tìm thấy từ phù hợp';
          });
        }
      }
      // Dịch từ Latin sang Tiếng Việt
      else if (_sourceLanguage == 'Latin (Champa)' && _targetLanguage == 'Tiếng Việt') {
        results = await _dictionaryService.searchByLatin(query);
        if (results.isNotEmpty) {
          final translations = results.map((e) => '${e.vietnameseMeaning}\n(${e.champaWord})').join('\n\n');
          setState(() {
            _targetController.text = translations;
          });
        } else {
          setState(() {
            _targetController.text = 'Không tìm thấy từ phù hợp';
          });
        }
      }
      // Dịch từ Latin sang Chữ Champa
      else if (_sourceLanguage == 'Latin (Champa)' && _targetLanguage == 'Chữ Champa') {
        results = await _dictionaryService.searchByLatin(query);
        if (results.isNotEmpty) {
          final translations = results.map((e) => e.champaWord).join('\n');
          setState(() {
            _targetController.text = translations;
          });
        } else {
          setState(() {
            _targetController.text = 'Không tìm thấy từ phù hợp';
          });
        }
      }
      // Dịch từ Chữ Champa sang Latin
      else if (_sourceLanguage == 'Chữ Champa' && _targetLanguage == 'Latin (Champa)') {
        results = await _dictionaryService.searchByChampa(query);
        if (results.isNotEmpty) {
          final translations = results.map((e) => e.latinTranscription).join('\n');
          setState(() {
            _targetController.text = translations;
          });
        } else {
          setState(() {
            _targetController.text = 'Không tìm thấy từ phù hợp';
          });
        }
      }
      // Dịch Tiếng Anh
      else if (_sourceLanguage == 'Tiếng Anh' || _targetLanguage == 'Tiếng Anh') {
        results = await _dictionaryService.searchAll(query);
        if (results.isNotEmpty) {
          if (_targetLanguage == 'Chữ Champa') {
            final translations = results.map((e) => '${e.champaWord} (${e.latinTranscription})').join('\n');
            setState(() {
              _targetController.text = translations;
            });
          } else if (_targetLanguage == 'Latin (Champa)') {
            final translations = results.map((e) => e.latinTranscription).join('\n');
            setState(() {
              _targetController.text = translations;
            });
          } else if (_targetLanguage == 'Tiếng Việt') {
            final translations = results.map((e) => e.vietnameseMeaning).join('\n');
            setState(() {
              _targetController.text = translations;
            });
          } else {
            final translations = results.map((e) => e.englishMeaning).join('\n');
            setState(() {
              _targetController.text = translations;
            });
          }
        } else {
          setState(() {
            _targetController.text = 'Không tìm thấy từ phù hợp';
          });
        }
      }
      else {
        setState(() {
          _targetController.text = 'Cặp ngôn ngữ này chưa được hỗ trợ';
        });
      }
    } catch (e) {
      setState(() {
        _targetController.text = 'Lỗi: $e';
      });
    } finally {
      setState(() {
        _isTranslating = false;
      });
    }
  }

  void _copyToClipboard() {
    if (_targetController.text.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: _targetController.text));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã sao chép vào clipboard'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _clearText() {
    setState(() {
      _sourceController.clear();
      _targetController.clear();
    });
  }

  @override
  void dispose() {
    _sourceController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dịch văn bản'),
        backgroundColor: const Color(0xFF8B1538),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Language selector bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: _LanguageDropdown(
                    value: _sourceLanguage,
                    languages: _languages,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _sourceLanguage = value;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: const Icon(Icons.swap_horiz, size: 28),
                  onPressed: _swapLanguages,
                  color: const Color(0xFF8B1538),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _LanguageDropdown(
                    value: _targetLanguage,
                    languages: _languages,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _targetLanguage = value;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          
          Expanded(
            child: Column(
              children: [
                // Source text area
                Expanded(
                  child: Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _sourceController,
                            maxLines: null,
                            expands: true,
                            decoration: InputDecoration(
                              hintText: 'Nhập văn bản để dịch (VD: vua, thời gian, chiến thắng...)',
                              hintStyle: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 16,
                              ),
                              border: InputBorder.none,
                            ),
                            style: const TextStyle(fontSize: 16),
                            onChanged: (text) {
                              if (text.isNotEmpty) {
                                _translateText();
                              } else {
                                setState(() {
                                  _targetController.clear();
                                });
                              }
                            },
                          ),
                        ),
                        if (_isTranslating)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8.0),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                                SizedBox(width: 8),
                                Text('Đang dịch...', style: TextStyle(color: Colors.grey)),
                              ],
                            ),
                          ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (_sourceController.text.isNotEmpty)
                              IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: _clearText,
                                color: Colors.grey[600],
                              ),
                            IconButton(
                              icon: const Icon(Icons.mic),
                              onPressed: () {
                                // TODO: Implement voice input
                              },
                              color: const Color(0xFF8B1538),
                            ),
                            IconButton(
                              icon: const Icon(Icons.camera_alt),
                              onPressed: () {
                                // TODO: Navigate to image search
                                Navigator.pop(context);
                              },
                              color: const Color(0xFF8B1538),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                
                const Divider(height: 1, thickness: 2),
                
                // Target text area
                Expanded(
                  child: Container(
                    color: Colors.grey[50],
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _targetController,
                            maxLines: null,
                            expands: true,
                            readOnly: true,
                            decoration: InputDecoration(
                              hintText: 'Bản dịch',
                              hintStyle: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 16,
                              ),
                              border: InputBorder.none,
                            ),
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                        if (_targetController.text.isNotEmpty)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.copy),
                                onPressed: _copyToClipboard,
                                color: const Color(0xFF8B1538),
                                tooltip: 'Sao chép',
                              ),
                              IconButton(
                                icon: const Icon(Icons.share),
                                onPressed: () {
                                  // TODO: Share translation
                                },
                                color: Colors.grey[600],
                                tooltip: 'Chia sẻ',
                              ),
                            ],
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
    );
  }
}

class _LanguageDropdown extends StatelessWidget {
  final String value;
  final List<String> languages;
  final ValueChanged<String?> onChanged;

  const _LanguageDropdown({
    required this.value,
    required this.languages,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF8B1538)),
          style: const TextStyle(
            color: Color(0xFF8B1538),
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          items: languages.map((String language) {
            return DropdownMenuItem<String>(
              value: language,
              child: Text(language),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
