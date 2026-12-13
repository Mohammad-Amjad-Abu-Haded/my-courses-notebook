import 'package:flutter/foundation.dart';

import '../data/app_exception.dart';
import '../data/course_repository.dart';
import '../models/course.dart';

class CoursesState extends ChangeNotifier {
  CoursesState(this._repository);

  final CourseRepository _repository;

  List<Course> courses = [];
  bool isLoading = false;
  String? error;

  Course? findById(int id) {
    for (final course in courses) {
      if (course.id == id) return course;
    }
    return null;
  }

  void clear() {
    courses = [];
    error = null;
    notifyListeners();
  }

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      courses = await _repository.getCourses();
    } catch (e) {
      error = errorMessage(e);
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> create(CourseInput input) async {
    courses = [...courses, await _repository.createCourse(input)];
    notifyListeners();
  }

  Future<void> update(int id, CourseInput input) async {
    final updated = await _repository.updateCourse(id, input);
    courses = [for (final course in courses) course.id == id ? updated : course];
    notifyListeners();
  }

  Future<void> delete(int id) async {
    await _repository.deleteCourse(id);
    courses = courses.where((course) => course.id != id).toList();
    notifyListeners();
  }
}
