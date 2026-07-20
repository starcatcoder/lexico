import 'package:flutter/material.dart';
import 'dart:math';

class ReadingSessionController extends ChangeNotifier {
  // =====================================================
  // CONFIGURAÇÃO
  // =====================================================

  static const int _maxWordsMemory = 250000;

  // =====================================================
  // TEXTO
  // =====================================================

  final List<String> _displayWords = [];
  final List<String> _sentences = [];
  final List<int> _wordSentenceMap = [];

  
  final Set<String> _favorites = {};
  bool _wasLimited = false;

  String? _currentActiveText;
  String _originalText = '';
  String? _documentId;

  final GlobalKey activeWordKey = GlobalKey();

  // =====================================================
  // ESTADO
  // =====================================================

  int _currentIndex = 0;
  int _totalReadItems = 0;
  double _currentRate = 1.0;
  bool _isPlaying = false;

  DateTime? _sessionStart;
  DateTime? _lastPlayTime;
  Duration _accumulatedReadingTime = Duration.zero;

  // =====================================================
  // GETTERS
  // =====================================================

  String? get currentActiveText => _currentActiveText;
  String get originalText => _originalText;
  String get fullText => _originalText;
  String? get documentId => _documentId;
  
  List<String> get displayList => List.unmodifiable(_displayWords);
  List<String> get sentences => List.unmodifiable(_sentences);
  bool get hasContent => _displayWords.isNotEmpty;
  bool get documentWasLimited => _wasLimited;
  
  int get currentIndex => _currentIndex;
  int get currentWordIndex => _currentIndex;
  double get currentRate => _currentRate;
  bool get isPlaying => _isPlaying;
  int get totalItems => _displayWords.length;
  int get readItems => _totalReadItems;
  Duration get accumulatedReadingTime => _accumulatedReadingTime;

  String get currentWord {
    if (_displayWords.isEmpty) return '';
    if (_currentIndex < 0 || _currentIndex >= _displayWords.length) return '';
    return _displayWords[_currentIndex];
  }

  String get currentSentence {
    if (_sentences.isEmpty || _wordSentenceMap.isEmpty) return '';
    if (_currentIndex >= _wordSentenceMap.length) return '';

    final sentenceIndex = _wordSentenceMap[_currentIndex];
    if (sentenceIndex >= _sentences.length) return '';

    return _sentences[sentenceIndex];
  }

  int get currentSentenceIndex {
    if (_wordSentenceMap.isEmpty || _currentIndex >= _wordSentenceMap.length) {
      return 0;
    }
    return _wordSentenceMap[_currentIndex];
  }

  String get remainingText {
    if (_currentIndex >= _displayWords.length) return '';
    return _displayWords.skip(_currentIndex).join(' ');
  }

  // =====================================================
  // PROGRESSO
  // =====================================================

  double get progress {
    if (_displayWords.isEmpty) return 0;
    final value = (_currentIndex + 1) / _displayWords.length;
    return value.clamp(0.0, 1.0);
  }

  int get progressPercent => (progress * 100).round();

  bool get isFirstWord => _currentIndex <= 0;

  bool get isLastWord {
    if (_displayWords.isEmpty) return true;
    return _currentIndex >= _displayWords.length - 1;
  }

  // =====================================================
  // TEMPO RESTANTE
  // =====================================================

  Duration get estimatedRemainingTime {
    if (_currentIndex < 20 || _accumulatedReadingTime.inSeconds <= 0) {
      return Duration.zero;
    }

    final seconds = _accumulatedReadingTime.inSeconds;
    final wordsPerSecond = _currentIndex / seconds;

    if (wordsPerSecond <= 0) return Duration.zero;

    final remaining = _displayWords.length - _currentIndex;
    return Duration(seconds: (remaining / wordsPerSecond).round());
  }

  // =====================================================
  // DOCUMENTO
  // =====================================================

  void loadDocument(String text, {String? id}) {
    _documentId = id;
    setCurrentText(text);
  }

  void setCurrentText(String text) {
    _currentActiveText = text;
    prepareText(text);
  }

  void prepareText(String text) {
    final clean = text
        .replaceAll('\r', '')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();

    if (clean.isEmpty) {
      clear();
      return;
    }

    _originalText = clean;
    _displayWords.clear();
    _sentences.clear();
    _wordSentenceMap.clear();
    _wasLimited = false;

    final parsed = clean
        .split(RegExp(r'(?<=[.!?])\s+|\n{2,}'))
        .where((e) => e.trim().length > 2)
        .toList();

    _sentences.addAll(parsed);

    for (int i = 0; i < _sentences.length; i++) {
      if (_displayWords.length >= _maxWordsMemory) {
        _wasLimited = true;
        break;
      }

      final words = _sentences[i]
          .split(RegExp(r'\s+'))
          .where((e) => e.trim().isNotEmpty);

      for (final word in words) {
        if (_displayWords.length >= _maxWordsMemory) {
          _wasLimited = true;
          break;
        }
        _displayWords.add(word);
        _wordSentenceMap.add(i);
      }
    }

    _currentIndex = 0;
    _totalReadItems = 0;
    _sessionStart = DateTime.now();
    _lastPlayTime = null;
    _accumulatedReadingTime = Duration.zero;
    _isPlaying = false;
    notifyListeners();
  }

  // =====================================================
  // VELOCIDADE
  // =====================================================

  void setRate(double value) {
    _currentRate = value.clamp(0.2, 2.0);
    notifyListeners();
  }

  // =====================================================
  // FAVORITOS
  // =====================================================

  bool isFavorite(String text) => _favorites.contains(text);

  void toggleFavorite(String text) {
    if (text.trim().isEmpty) return;
    if (_favorites.contains(text)) {
      _favorites.remove(text);
    } else {
      _favorites.add(text);
    }
    notifyListeners();
  }

  List<String> get favoriteTexts => List.unmodifiable(_favorites);

  void clearFavorites() {
    _favorites.clear();
    notifyListeners();
  }

  // =====================================================
  // NAVEGAÇÃO
  // =====================================================

  void next() {
    if (isLastWord) return;
    syncWord(_currentIndex + 1);
  }

  void previous() {
    if (isFirstWord) return;
    syncWord(_currentIndex - 1);
  }

  void jumpTo(int index) {
    if (_displayWords.isEmpty) return;
    final safeIndex = index.clamp(0, _displayWords.length - 1);
    syncWord(safeIndex);
  }

  void syncWord(int index) {
    if (_displayWords.isEmpty) return;
    
    final safeIndex = index.clamp(0, _displayWords.length - 1);
    _currentIndex = safeIndex;
    
    _totalReadItems = max(_totalReadItems, safeIndex + 1);
    
    notifyListeners();
  }

  void restorePosition(int index) {
    if (_displayWords.isEmpty) return;
    _currentIndex = index.clamp(0, _displayWords.length - 1);
    _totalReadItems = _currentIndex.clamp(0, _displayWords.length).toInt();
    notifyListeners();
  }

  void resetPosition() {
    _currentIndex = 0;
    _totalReadItems = 0;
    notifyListeners();
  }

  // =====================================================
  // PLAY / PAUSE / STOP
  // =====================================================

  Future<void> play() async {
    if (_isPlaying) return;
    _isPlaying = true;
    _sessionStart ??= DateTime.now();
    _lastPlayTime = DateTime.now();
    notifyListeners();
  }

  Future<void> pause() async {
    if (!_isPlaying) return;
    if (_lastPlayTime != null) {
      _accumulatedReadingTime += DateTime.now().difference(_lastPlayTime!);
    }
    _lastPlayTime = null;
    _isPlaying = false;
    notifyListeners();
  }

  Future<void> stop() async {
    await pause();

    _currentIndex = 0;
    _totalReadItems = 0;
    _isPlaying = false;

    _sessionStart = null;
    _lastPlayTime = null;
    _accumulatedReadingTime = Duration.zero;

    notifyListeners();
  }

  // =====================================================
  // ESTATÍSTICAS
  // =====================================================

  Duration get totalSessionTime {
    if (_sessionStart == null) return Duration.zero;
    if (_lastPlayTime == null) return _accumulatedReadingTime;
    return _accumulatedReadingTime + DateTime.now().difference(_lastPlayTime!);
  }

  double get wordsPerMinute {
    final seconds = totalSessionTime.inSeconds;
    if (seconds <= 0) return 0;
    return (_totalReadItems / seconds * 60);
  }

  // =====================================================
  // LIMPEZA / LIFECYCLE
  // =====================================================

  void clear() {
    _displayWords.clear();
    _sentences.clear();
    _wordSentenceMap.clear();
    _originalText = '';
    _currentActiveText = null;
    _documentId = null;
    _currentIndex = 0;
    _totalReadItems = 0;
    _currentRate = 1.0;
    _isPlaying = false;
    _sessionStart = null;
    _lastPlayTime = null;
    _accumulatedReadingTime = Duration.zero;
    _wasLimited = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _displayWords.clear();
    _sentences.clear();
    _wordSentenceMap.clear();
    _favorites.clear();
    super.dispose();
  }
}