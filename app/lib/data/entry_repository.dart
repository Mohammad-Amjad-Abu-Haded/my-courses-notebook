import 'dart:typed_data';

import '../models/entry.dart';

abstract class EntryRepository {
  Future<List<Entry>> getEntries(int courseId, {String query = '', EntryType? type, bool bookmarkedOnly = false});
  Future<List<Entry>> getImportantDates();
  Future<Entry> createEntry(int courseId, EntryInput input);
  Future<Entry> updateEntry(int id, EntryInput input);
  Future<void> deleteEntry(int id);
  Future<Entry> setBookmark(int id, bool isBookmarked);
  Future<Entry> saveAttachment(int id, Uint8List bytes, String fileName);
  Future<Entry> removeAttachment(int id);
}
