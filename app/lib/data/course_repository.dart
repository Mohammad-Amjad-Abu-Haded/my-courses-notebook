import '../models/course.dart';

abstract class CourseRepository {
  Future<List<Course>> getCourses();
  Future<Course> createCourse(CourseInput input);
  Future<Course> updateCourse(int id, CourseInput input);
  Future<void> deleteCourse(int id);
}
