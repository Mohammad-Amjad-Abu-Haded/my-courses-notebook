import '../../models/course.dart';
import '../course_repository.dart';
import 'mock_store.dart';

class MockCourseRepository implements CourseRepository {
  MockCourseRepository(this._store);

  final MockStore _store;

  @override
  Future<List<Course>> getCourses() async {
    await simulateDelay();
    return List.of(_store.courses);
  }

  @override
  Future<Course> createCourse(CourseInput input) async {
    await simulateDelay();
    final course = _build(_store.nextId(), input, DateTime.now());
    _store.courses.add(course);
    return course;
  }

  @override
  Future<Course> updateCourse(int id, CourseInput input) async {
    await simulateDelay();
    final index = _store.courses.indexWhere((course) => course.id == id);
    return _store.courses[index] = _build(id, input, _store.courses[index].createdAt);
  }

  @override
  Future<void> deleteCourse(int id) async {
    await simulateDelay();
    _store.courses.removeWhere((course) => course.id == id);
    _store.entries.removeWhere((entry) => entry.courseId == id);
  }

  Course _build(int id, CourseInput input, DateTime createdAt) => Course(
    id: id,
    userId: 1,
    name: input.name,
    code: input.code,
    instructor: input.instructor,
    description: input.description,
    color: input.color,
    createdAt: createdAt,
  );
}
