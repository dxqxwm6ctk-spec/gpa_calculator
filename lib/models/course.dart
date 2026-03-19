class Course {
  final String id;
  final String name;
  final int creditHours;
  final double grade; // Grade out of 100

  Course({
    required this.id,
    required this.name,
    required this.creditHours,
    required this.grade,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'creditHours': creditHours,
      'grade': grade,
    };
  }

  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'],
      name: map['name'],
      creditHours: map['creditHours'],
      grade: map['grade'],
    );
  }
}
