class CourseInput {
  const CourseInput({
    required this.name,
    required this.code,
    required this.instructor,
    required this.description,
    required this.color,
  });

  final String name;
  final String code;
  final String instructor;
  final String description;
  final String color;

  Map<String, dynamic> toJson() => {
    'name': name,
    'code': code,
    'instructor': instructor,
    'description': description,
    'color': color,
  };
}

class Course {
  const Course({
    required this.id,
    required this.userId,
    required this.name,
    required this.code,
    required this.instructor,
    required this.description,
    required this.color,
    required this.createdAt,
  });

  final int id;
  final int userId;
  final String name;
  final String code;
  final String instructor;
  final String description;
  final String color;
  final DateTime createdAt;

  factory Course.fromJson(Map<String, dynamic> json) => Course(
    id: json['id'] as int,
    userId: json['userId'] as int,
    name: json['name'] as String,
    code: json['code'] as String,
    instructor: json['instructor'] as String,
    description: json['description'] as String,
    color: json['color'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'name': name,
    'code': code,
    'instructor': instructor,
    'description': description,
    'color': color,
    'createdAt': createdAt.toUtc().toIso8601String(),
  };
}
