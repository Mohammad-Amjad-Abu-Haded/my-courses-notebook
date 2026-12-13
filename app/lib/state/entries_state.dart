import 'package:flutter/foundation.dart';

import '../data/app_exception.dart';
import '../data/entry_repository.dart';
import '../models/entry.dart';

class EntriesState extends ChangeNotifier {
  EntriesState(this._repository);

  final EntryRepository _repository;

  int? courseId;
  String query = '';
  EntryType? type;
  bool bookmarkedOnly = false;

  List<Entry> entries = [];
  bool isLoading = false;
  String? error;
  int _lastRequest = 0;

  List<Entry> importantDates = [];
  bool isLoadingDates = false;
  String? datesError;

  bool get hasFilters => query.isNotEmpty || type != null || bookmarkedOnly;

  void clear() {
    _lastRequest++;
    courseId = null;
    entries = [];
    error = null;
    importantDates = [];
    datesError = null;
    notifyListeners();
  }

  Future<void> openCourse(int id) {
    courseId = id;
    query = '';
    type = null;
    bookmarkedOnly = false;
    entries = [];
    return loadEntries();
  }

  Future<void> setQuery(String value) {
    query = value;
    return loadEntries();
  }

  Future<void> setType(EntryType? value) {
    type = value;
    return loadEntries();
  }

  Future<void> setBookmarkedOnly(bool value) {
    bookmarkedOnly = value;
    return loadEntries();
  }

  Future<void> loadEntries({bool silent = false}) async {
    final id = courseId;
    if (id == null) return;
    final request = ++_lastRequest;
    isLoading = !silent;
    error = null;
    notifyListeners();
    try {
      final result = await _repository.getEntries(id, query: query, type: type, bookmarkedOnly: bookmarkedOnly);
      if (request != _lastRequest) return;
      entries = result;
    } catch (e) {
      if (request != _lastRequest) return;
      error = errorMessage(e);
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> loadImportantDates({bool silent = false}) async {
    isLoadingDates = !silent;
    datesError = null;
    notifyListeners();
    try {
      importantDates = await _repository.getImportantDates();
    } catch (e) {
      datesError = errorMessage(e);
    }
    isLoadingDates = false;
    notifyListeners();
  }

  Future<Entry> create(int courseId, EntryInput input) => _change(_repository.createEntry(courseId, input));

  Future<Entry> update(int id, EntryInput input) => _change(_repository.updateEntry(id, input));

  Future<void> delete(int id) => _change(_repository.deleteEntry(id));

  Future<Entry> toggleBookmark(Entry entry) => _change(_repository.setBookmark(entry.id, !entry.isBookmarked));

  Future<Entry> saveAttachment(int id, Uint8List bytes, String fileName) =>
      _change(_repository.saveAttachment(id, bytes, fileName));

  Future<Entry> removeAttachment(int id) => _change(_repository.removeAttachment(id));

  Future<T> _change<T>(Future<T> operation) async {
    final result = await operation;
    loadEntries(silent: true);
    loadImportantDates(silent: true);
    return result;
  }
}
