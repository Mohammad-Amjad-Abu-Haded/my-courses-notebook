import 'dart:typed_data';

import '../../models/entry.dart';
import '../entry_repository.dart';
import 'mock_store.dart';

class MockEntryRepository implements EntryRepository {
  MockEntryRepository(this._store);

  final MockStore _store;

  @override
  Future<List<Entry>> getEntries(
    int courseId, {
    String query = '',
    EntryType? type,
    bool bookmarkedOnly = false,
  }) async {
    await simulateDelay();
    final text = query.trim().toLowerCase();
    final result = _store.entries.where((entry) {
      return entry.courseId == courseId &&
          (type == null || entry.type == type) &&
          (!bookmarkedOnly || entry.isBookmarked) &&
          (entry.title.toLowerCase().contains(text) || entry.content.toLowerCase().contains(text));
    });
    return result.toList().reversed.toList();
  }

  @override
  Future<List<Entry>> getImportantDates() async {
    await simulateDelay();
    return _store.entries.where((entry) => entry.eventDate != null).toList()
      ..sort((a, b) => a.eventDate!.compareTo(b.eventDate!));
  }

  @override
  Future<Entry> createEntry(int courseId, EntryInput input) async {
    await simulateDelay();
    final entry = Entry(
      id: _store.nextId(),
      courseId: courseId,
      title: input.title,
      content: input.content,
      type: input.type,
      eventDate: input.eventDate,
      createdAt: DateTime.now(),
    );
    _store.entries.add(entry);
    return entry;
  }

  @override
  Future<Entry> updateEntry(int id, EntryInput input) {
    return _replace(id, (entry) => _copy(entry, input: input));
  }

  @override
  Future<void> deleteEntry(int id) async {
    await simulateDelay();
    _store.entries.removeWhere((entry) => entry.id == id);
  }

  @override
  Future<Entry> setBookmark(int id, bool isBookmarked) {
    return _replace(id, (entry) => _copy(entry, isBookmarked: isBookmarked));
  }

  @override
  Future<Entry> saveAttachment(int id, Uint8List bytes, String fileName) {
    return _replace(id, (entry) => _copy(entry, attachmentPath: fileName, attachmentBytes: bytes));
  }

  @override
  Future<Entry> removeAttachment(int id) {
    return _replace(id, (entry) => _copy(entry, removeAttachment: true));
  }

  Future<Entry> _replace(int id, Entry Function(Entry) change) async {
    await simulateDelay();
    final index = _store.entries.indexWhere((entry) => entry.id == id);
    return _store.entries[index] = change(_store.entries[index]);
  }

  Entry _copy(
    Entry entry, {
    EntryInput? input,
    bool? isBookmarked,
    String? attachmentPath,
    Uint8List? attachmentBytes,
    bool removeAttachment = false,
  }) {
    return Entry(
      id: entry.id,
      courseId: entry.courseId,
      title: input?.title ?? entry.title,
      content: input?.content ?? entry.content,
      type: input?.type ?? entry.type,
      eventDate: input == null ? entry.eventDate : input.eventDate,
      createdAt: entry.createdAt,
      isBookmarked: isBookmarked ?? entry.isBookmarked,
      attachmentPath: removeAttachment ? null : attachmentPath ?? entry.attachmentPath,
      attachmentBytes: removeAttachment ? null : attachmentBytes ?? entry.attachmentBytes,
    );
  }
}
