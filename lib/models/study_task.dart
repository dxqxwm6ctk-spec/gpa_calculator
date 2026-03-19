class StudyTask {
  final String id;
  final String title;
  final DateTime date;
  final bool isCompleted;
  final String type; // 'Study', 'Exam', 'Assignment'

  StudyTask({
    required this.id,
    required this.title,
    required this.date,
    this.isCompleted = false,
    this.type = 'Study',
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'date': date.toIso8601String(),
    'isCompleted': isCompleted,
    'type': type,
  };

  factory StudyTask.fromMap(Map<String, dynamic> map) => StudyTask(
    id: map['id'],
    title: map['title'],
    date: DateTime.parse(map['date']),
    isCompleted: map['isCompleted'] ?? false,
    type: map['type'] ?? 'Study',
  );
}
