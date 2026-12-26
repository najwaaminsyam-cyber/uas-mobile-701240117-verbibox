import 'package:flutter/foundation.dart';

import '../models/word.dart';
import '../services/database_service.dart';

class WordProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  List<Word> _words = [];
  String _query = '';
  String selectedType = 'Semua';
  bool isLoading = false;
  String? error;

  List<Word> get words => _words;

  List<Word> get filteredWords {
    final q = _query.trim().toLowerCase();
    return _words
        .where(
          (w) =>
              (selectedType == 'Semua' ||
                  (selectedType == 'Disimpan' && w.isSaved) ||
                  w.type == selectedType) &&
              (w.english.toLowerCase().contains(q) ||
                  w.meaning.toLowerCase().contains(q)),
        )
        .toList();
  }

  void search(String text) {
    _query = text;
    notifyListeners();
  }

  void setType(String type) {
    selectedType = type;
    notifyListeners();
  }

  Future<void> loadWords() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      _words = await _db.getWords();
    } catch (e) {
      error = 'Gagal memuat kosakata';
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> addWord(Word word) async {
    await _db.addWord(word);
    await loadWords();
  }

  Future<void> updateWord(Word word) async {
    await _db.updateWord(word);
    await loadWords();
  }

  Future<void> deleteWord(int id) async {
    await _db.deleteWord(id);
    await loadWords();
  }

  Future<void> toggleSaved(Word word) async {
    await _db.setSaved(word.id!, !word.isSaved);
    _words = await _db.getWords();
    notifyListeners();
  }
}
