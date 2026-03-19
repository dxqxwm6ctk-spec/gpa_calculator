import 'course.dart';

class Semester {
  final String id;
  final String name;
  final List<Course> courses;

  Semester({
    required this.id,
    required this.name,
    required this.courses,
  });

  double get gpa {
    if (courses.isEmpty) return 0.0;
    double totalPoints = 0.0;
    int totalCredits = 0;
    for (var course in courses) {
      totalPoints += (course.grade * course.creditHours);
      totalCredits += course.creditHours;
    }
    return totalCredits == 0 ? 0.0 : totalPoints / totalCredits;
  }

  int get totalHours => courses.fold(0, (sum, c) => sum + c.creditHours);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'courses': courses.map((x) => x.toMap()).toList(),
    };
  }

  factory Semester.fromMap(Map<String, dynamic> map) {
    return Semester(
      id: map['id'],
      name: map['name'],
      courses: List<Course>.from(map['courses']?.map((x) => Course.fromMap(x))),
    );
  }
}
