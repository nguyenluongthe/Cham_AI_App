import 'package:flutter/material.dart';
import 'dart:math';
import '../services/dictionary_service.dart';
import '../models/dictionary_entry_model.dart';

enum QuizType {
  recognition,   // Nhận dạng chữ
  matching,      // Ghép nghĩa
  pronunciation, // Luyện đọc
}

class QuizScreen extends StatefulWidget {
  final QuizType quizType;

  const QuizScreen({
    super.key,
    required this.quizType,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final DictionaryService _dictionaryService = DictionaryService();
  List<DictionaryEntry> _allWords = [];
  List<DictionaryEntry> _quizWords = [];
  int _currentQuestionIndex = 0;
  int _score = 0;
  int _totalQuestions = 10;
  bool _isLoading = true;
  bool _hasAnswered = false;
  int? _selectedAnswerIndex;
  List<String> _currentOptions = [];

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    try {
      final words = await _dictionaryService.searchAll('');
      setState(() {
        _allWords = words;
        _generateQuiz();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _generateQuiz() {
    if (_allWords.isEmpty) return;
    
    final random = Random();
    _quizWords = (_allWords.toList()..shuffle(random)).take(_totalQuestions).toList();
    _generateOptions();
  }

  void _generateOptions() {
    if (_quizWords.isEmpty || _currentQuestionIndex >= _quizWords.length) return;
    
    final currentWord = _quizWords[_currentQuestionIndex];
    final random = Random();
    
    List<String> options = [];
    
    switch (widget.quizType) {
      case QuizType.recognition:
        // Hiện chữ Champa, chọn nghĩa tiếng Việt
        options.add(currentWord.vietnameseMeaning);
        
        // Thêm 3 đáp án sai
        final wrongWords = _allWords.where((w) => w.id != currentWord.id).toList()..shuffle(random);
        for (var i = 0; i < 3 && i < wrongWords.length; i++) {
          options.add(wrongWords[i].vietnameseMeaning);
        }
        break;
        
      case QuizType.matching:
        // Hiện chữ Latin, chọn chữ Champa
        options.add(currentWord.champaWord);
        
        final wrongWords = _allWords.where((w) => w.id != currentWord.id).toList()..shuffle(random);
        for (var i = 0; i < 3 && i < wrongWords.length; i++) {
          options.add(wrongWords[i].champaWord);
        }
        break;
        
      case QuizType.pronunciation:
        // Hiện chữ Champa, chọn cách đọc Latin
        options.add(currentWord.latinTranscription);
        
        final wrongWords = _allWords.where((w) => w.id != currentWord.id).toList()..shuffle(random);
        for (var i = 0; i < 3 && i < wrongWords.length; i++) {
          options.add(wrongWords[i].latinTranscription);
        }
        break;
    }
    
    options.shuffle(random);
    setState(() {
      _currentOptions = options;
    });
  }

  void _answerQuestion(int selectedIndex) {
    if (_hasAnswered) return;
    
    setState(() {
      _hasAnswered = true;
      _selectedAnswerIndex = selectedIndex;
      
      final currentWord = _quizWords[_currentQuestionIndex];
      String correctAnswer = '';
      
      switch (widget.quizType) {
        case QuizType.recognition:
          correctAnswer = currentWord.vietnameseMeaning;
          break;
        case QuizType.matching:
          correctAnswer = currentWord.champaWord;
          break;
        case QuizType.pronunciation:
          correctAnswer = currentWord.latinTranscription;
          break;
      }
      
      if (_currentOptions[selectedIndex] == correctAnswer) {
        _score++;
      }
    });
    
    // Tự động chuyển câu sau 1.5 giây
    Future.delayed(const Duration(milliseconds: 1500), () {
      _nextQuestion();
    });
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _totalQuestions - 1) {
      setState(() {
        _currentQuestionIndex++;
        _hasAnswered = false;
        _selectedAnswerIndex = null;
        _generateOptions();
      });
    } else {
      _showResult();
    }
  }

  void _showResult() {
    final percentage = (_score / _totalQuestions * 100).round();
    String message = '';
    String emoji = '';
    
    if (percentage >= 80) {
      message = 'Xuất sắc!';
      emoji = '🎉';
    } else if (percentage >= 60) {
      message = 'Tốt lắm!';
      emoji = '👏';
    } else if (percentage >= 40) {
      message = 'Cố gắng thêm!';
      emoji = '💪';
    } else {
      message = 'Hãy học thêm nhé!';
      emoji = '📚';
    }
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('$emoji Kết quả'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              '$_score/$_totalQuestions',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Color(0xFF8B1538),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$percentage%',
              style: const TextStyle(fontSize: 24, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Quay lại'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _currentQuestionIndex = 0;
                _score = 0;
                _hasAnswered = false;
                _selectedAnswerIndex = null;
                _generateQuiz();
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8B1538),
              foregroundColor: Colors.white,
            ),
            child: const Text('Chơi lại'),
          ),
        ],
      ),
    );
  }

  String _getQuizTitle() {
    switch (widget.quizType) {
      case QuizType.recognition:
        return 'Nhận dạng chữ';
      case QuizType.matching:
        return 'Ghép nghĩa';
      case QuizType.pronunciation:
        return 'Luyện đọc';
    }
  }

  String _getQuestionPrompt() {
    switch (widget.quizType) {
      case QuizType.recognition:
        return 'Chữ này có nghĩa là gì?';
      case QuizType.matching:
        return 'Chữ Champa tương ứng là?';
      case QuizType.pronunciation:
        return 'Cách đọc chính xác là?';
    }
  }

  String _getQuestionText() {
    if (_quizWords.isEmpty || _currentQuestionIndex >= _quizWords.length) return '';
    
    final currentWord = _quizWords[_currentQuestionIndex];
    
    switch (widget.quizType) {
      case QuizType.recognition:
        return currentWord.champaWord;
      case QuizType.matching:
        return currentWord.latinTranscription;
      case QuizType.pronunciation:
        return currentWord.champaWord;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_getQuizTitle()),
          backgroundColor: const Color(0xFF8B1538),
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_allWords.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_getQuizTitle()),
          backgroundColor: const Color(0xFF8B1538),
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text('Không có dữ liệu để tạo quiz'),
        ),
      );
    }

    final currentWord = _quizWords.isNotEmpty && _currentQuestionIndex < _quizWords.length
        ? _quizWords[_currentQuestionIndex]
        : null;
    
    if (currentWord == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_getQuizTitle()),
          backgroundColor: const Color(0xFF8B1538),
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text('Lỗi tải câu hỏi'),
        ),
      );
    }

    String correctAnswer = '';
    switch (widget.quizType) {
      case QuizType.recognition:
        correctAnswer = currentWord.vietnameseMeaning;
        break;
      case QuizType.matching:
        correctAnswer = currentWord.champaWord;
        break;
      case QuizType.pronunciation:
        correctAnswer = currentWord.latinTranscription;
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_getQuizTitle()),
        backgroundColor: const Color(0xFF8B1538),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Progress bar
          LinearProgressIndicator(
            value: (_currentQuestionIndex + 1) / _totalQuestions,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF8B1538)),
          ),
          
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Question counter
                  Text(
                    'Câu ${_currentQuestionIndex + 1}/$_totalQuestions',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Question prompt
                  Text(
                    _getQuestionPrompt(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Question text (Champa character or Latin)
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B1538).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF8B1538),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        _getQuestionText(),
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF8B1538),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Answer options
                  Expanded(
                    child: ListView.builder(
                      itemCount: _currentOptions.length,
                      itemBuilder: (context, index) {
                        final isCorrect = _currentOptions[index] == correctAnswer;
                        final isSelected = _selectedAnswerIndex == index;
                        
                        Color? backgroundColor;
                        Color? borderColor;
                        
                        if (_hasAnswered) {
                          if (isCorrect) {
                            backgroundColor = Colors.green[50];
                            borderColor = Colors.green;
                          } else if (isSelected && !isCorrect) {
                            backgroundColor = Colors.red[50];
                            borderColor = Colors.red;
                          }
                        }
                        
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () => _answerQuestion(index),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: backgroundColor ?? Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: borderColor ?? Colors.grey[300]!,
                                  width: 2,
                                ),
                                boxShadow: [
                                  if (!_hasAnswered)
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: borderColor?.withOpacity(0.1) ?? Colors.grey[100],
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: borderColor ?? Colors.grey[300]!,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        String.fromCharCode(65 + index), // A, B, C, D
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: borderColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      _currentOptions[index],
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                  ),
                                  if (_hasAnswered && isCorrect)
                                    const Icon(Icons.check_circle, color: Colors.green),
                                  if (_hasAnswered && isSelected && !isCorrect)
                                    const Icon(Icons.cancel, color: Colors.red),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  
                  // Score display
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.star, color: Color(0xFFD4A574)),
                        const SizedBox(width: 8),
                        Text(
                          'Điểm: $_score/$_totalQuestions',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
