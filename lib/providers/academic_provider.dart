import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/semester.dart';
import '../models/course.dart';
import '../models/goal.dart';
import '../models/study_task.dart';

class AcademicProvider extends ChangeNotifier {
  AcademicProvider() {
    _loadData();
  }

  final List<Semester> _semesters = [];
  final List<Course> _simulatedCourses = [];
  final List<StudyTask> _tasks = [];
  bool _isSimulationMode = false;
  Goal? _currentGoal;
  double _previousGpa = 0.0;
  int _previousCreditHours = 0;

  List<Semester> get semesters => _semesters;
  List<Course> get simulatedCourses => _simulatedCourses;
  List<StudyTask> get tasks => _tasks;
  bool get isSimulationMode => _isSimulationMode;
  Goal? get currentGoal => _currentGoal;
  double get previousGpa => _previousGpa;
  int get previousCreditHours => _previousCreditHours;

  // Global Calculations
  double get cumulativeGpa {
    double totalPoints = _previousGpa * _previousCreditHours;
    int totalCreditsCount = _previousCreditHours;

    for (var semester in _semesters) {
      for (var course in semester.courses) {
        totalPoints += (course.grade * course.creditHours);
        totalCreditsCount += course.creditHours;
      }
    }

    if (_isSimulationMode) {
      for (var course in _simulatedCourses) {
        totalPoints += (course.grade * course.creditHours);
        totalCreditsCount += course.creditHours;
      }
    }

    return totalCreditsCount == 0 ? 0.0 : totalPoints / totalCreditsCount;
  }

  int get totalCredits {
    int credits = _previousCreditHours;
    for (var semester in _semesters) {
      credits += semester.totalHours;
    }
    if (_isSimulationMode) {
      credits += _simulatedCourses.fold(0, (sum, c) => sum + c.creditHours);
    }
    return credits;
  }

  // Management Methods
  void toggleSimulationMode(bool value) {
    _isSimulationMode = value;
    notifyListeners();
  }

  void addSimulatedCourse(Course course) {
    _simulatedCourses.add(course);
    if (_isSimulationMode) notifyListeners();
  }

  void clearSimulation() {
    _simulatedCourses.clear();
    notifyListeners();
  }

  void addSemester(String name) {
    final newSemester = Semester(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      courses: [],
    );
    _semesters.add(newSemester);
    _saveData();
    notifyListeners();
  }

  void addTask(String title, DateTime date, String type) {
    _tasks.add(StudyTask(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      date: date,
      type: type,
    ));
    _saveData();
    notifyListeners();
  }

  void toggleTask(String taskId) {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = _tasks[index];
      _tasks[index] = StudyTask(
        id: task.id,
        title: task.title,
        date: task.date,
        isCompleted: !task.isCompleted,
        type: task.type,
      );
      _saveData();
      notifyListeners();
    }
  }

  void removeTask(String taskId) {
    _tasks.removeWhere((t) => t.id == taskId);
    _saveData();
    notifyListeners();
  }

  void addCourseToSemester(String semesterId, Course course) {
    final index = _semesters.indexWhere((s) => s.id == semesterId);
    if (index != -1) {
      _semesters[index].courses.add(course);
      _saveData();
      notifyListeners();
    }
  }

  void removeCourseFromSemester(String semesterId, String courseId) {
    final index = _semesters.indexWhere((s) => s.id == semesterId);
    if (index != -1) {
      _semesters[index].courses.removeWhere((c) => c.id == courseId);
      _saveData();
      notifyListeners();
    }
  }

  void setGoal(double targetGpa) {
    _currentGoal = Goal(targetGpa: targetGpa);
    _saveData();
    notifyListeners();
  }

  void updatePreviousData(double gpa, int hours) {
    _previousGpa = gpa;
    _previousCreditHours = hours;
    _saveData();
    notifyListeners();
  }

  // Smart Assistant Logic
  String get motivationalMessage {
    final gpa = cumulativeGpa;
    if (_semesters.isEmpty) return "Start your journey to excellence!";
    
    if (gpa >= 95) return "Brilliant! You're among the top elite students.";
    if (gpa >= 90) return "Excellent! Keep pushing for that perfect score.";
    if (gpa >= 80) return "Great job! You're performing very well.";
    if (gpa >= 70) return "Good progress. There's room for even more greatness.";
    return "Stay focused! Consistency is the key to success.";
  }

  String get performanceInsight {
    if (_semesters.length < 2) return "Keep adding semesters to see your trend.";
    final lastGpa = _semesters.last.gpa;
    final prevGpa = _semesters[_semesters.length - 2].gpa;
    
    if (lastGpa > prevGpa) return "Trending Up! Your performance improved this semester.";
    if (lastGpa < prevGpa) return "Stay resilient. A small dip is just a setup for a comeback.";
    return "Stable performance. Keep up the steady work!";
  }

  void updatePreviousAcademicData(double gpa, int hours) {
    _previousGpa = gpa;
    _previousCreditHours = hours;
    _saveData();
    notifyListeners();
  }

  Future<void> resetData() async {
    _semesters.clear();
    _tasks.clear();
    _currentGoal = null;
    _previousGpa = 0.0;
    _previousCreditHours = 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _saveData();
    notifyListeners();
  }

  // Smart Insights
  double get totalPoints {
    double points = _previousGpa * _previousCreditHours;
    for (var semester in _semesters) {
      for (var course in semester.courses) {
        points += (course.grade * course.creditHours);
      }
    }
    return points;
  }

  String predictRequiredGrade(double targetGpa, int futureCredits) {
    if (futureCredits <= 0) return "N/A";
    
    final currentPoints = totalPoints;
    final totalCreditsFuture = totalCredits + futureCredits;
    final totalPointsNeeded = targetGpa * totalCreditsFuture;
    final pointsNeeded = totalPointsNeeded - currentPoints;
    
    final requiredAverage = pointsNeeded / futureCredits;
    
    if (requiredAverage > 100) return 'Impossible (>100)';
    if (requiredAverage < 0) return 'Already Reached';
    return requiredAverage.toStringAsFixed(1);
  }

  // Persistence
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    
    _previousGpa = prefs.getDouble('previousGpa') ?? 0.0;
    _previousCreditHours = prefs.getInt('previousCreditHours') ?? 0;
    
    final semestersJson = prefs.getString('semesters_v2');
    if (semestersJson != null) {
      final List<dynamic> decoded = jsonDecode(semestersJson);
      _semesters.clear();
      _semesters.addAll(decoded.map((item) => Semester.fromMap(item)).toList());
    }

    final goalJson = prefs.getString('current_goal');
    if (goalJson != null) {
      _currentGoal = Goal.fromMap(jsonDecode(goalJson));
    }

    final tasksJson = prefs.getString('tasks');
    if (tasksJson != null) {
      final List<dynamic> decoded = jsonDecode(tasksJson);
      _tasks.clear();
      _tasks.addAll(decoded.map((x) => StudyTask.fromMap(x)).toList());
    }
    
    notifyListeners();
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('previousGpa', _previousGpa);
    await prefs.setInt('previousCreditHours', _previousCreditHours);
    
    final semestersJson = jsonEncode(_semesters.map((s) => s.toMap()).toList());
    await prefs.setString('semesters_v2', semestersJson);

    if (_currentGoal != null) {
      await prefs.setString('current_goal', jsonEncode(_currentGoal!.toMap()));
    }

    final tasksJson = jsonEncode(_tasks.map((t) => t.toMap()).toList());
    await prefs.setString('tasks', tasksJson);
  }
}
