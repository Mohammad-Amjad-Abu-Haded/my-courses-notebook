import 'dart:typed_data';

import '../utils/dates.dart';

enum EntryType {
  lectureNote('LECTURE_NOTE', 'Lecture note'),
  importantDate('IMPORTANT_DATE', 'Important date'),
  announcement('ANNOUNCEMENT', 'Announcement'),
  resource('RESOURCE', 'Resource'),
  generalNote('GENERAL_NOTE', 'General note');

  const EntryType(this.value, this.label);

  final String value;
  final String label;

  static EntryType fromValue(String value) => values.firstWhere((type) => type.value == value);
}

class EntryInput {
  const EntryInput({required this.title, required this.content, required this.type, this.eventDate});

  final String title;
  final String content;
  final EntryType type;
  final DateTime? eventDate;

  Map<String, dynamic> toJson() => {
    'title': title,
    'content': content,
    'type': type.value,
    'eventDate': eventDate == null ? null : formatDate(eventDate!),
  };
}

class Entry {
  const Entry({
    required this.id,
    required this.courseId,
    required this.title,
    required this.content,
    required this.type,
    this.eventDate,
    required this.createdAt,
    this.isBookmarked = false,
    this.attachmentPath,
    this.attachmentBytes,
  });

  final int id;
  final int courseId;
  final String title;
  final String content;
  final EntryType type;
  final DateTime? eventDate;
  final DateTime createdAt;
  final bool isBookmarked;
  final String? attachmentPath;
  final Uint8List? attachmentBytes;

  bool get hasAttachment => attachmentPath != null;

  factory Entry.fromJson(Map<String, dynamic> json) => Entry(
    id: json['id'] as int,
    courseId: json['courseId'] as int,
    title: json['title'] as String,
    content: json['content'] as String,
    type: EntryType.fromValue(json['type'] as String),
    eventDate: json['eventDate'] == null ? null : parseDateOnly(json['eventDate'] as String),
    createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
    isBookmarked: json['isBookmarked'] as bool,
    attachmentPath: json['attachmentPath'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'courseId': courseId,
    'title': title,
    'content': content,
    'type': type.value,
    'eventDate': eventDate == null ? null : formatDate(eventDate!),
    'createdAt': createdAt.toUtc().toIso8601String(),
    'isBookmarked': isBookmarked,
    'attachmentPath': attachmentPath,
  };
}
