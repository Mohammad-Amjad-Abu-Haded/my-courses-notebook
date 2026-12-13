import '../../models/course.dart';
import '../../models/entry.dart';

Future<void> simulateDelay() => Future.delayed(const Duration(milliseconds: 400));

class MockStore {
  final List<Course> courses = [];
  final List<Entry> entries = [];
  int _lastId = 0;

  int nextId() => ++_lastId;
}
