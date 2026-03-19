import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/course.dart';

class GpaProvider extends ChangeNotifier {
  GpaProvider() {
    _loadData();
  }
  final List<Course> _courses = [];
  double _previousGpa = 0.0;
  int _previousCreditHours = 0;

  List<Course> get courses => _courses;
  double get previousGpa => _previousGpa;
  int get previousCreditHours => _previousCreditHours;

  int get totalHours {
    return _previousCreditHours + semesterHours;
  }

  int get semesterHours {
    return _courses.fold(0, (sum, course) => sum + course.creditHours);
  }

  double get semesterGpa {
    if (_courses.isEmpty) return 0.0;
    double totalPoints = 0.0;
    int totalCredits = 0;

    for (var course in _courses) {
      totalPoints += (course.grade * course.creditHours);
      totalCredits += course.creditHours;
    }

    if (totalCredits == 0) return 0.0;
    return totalPoints / totalCredits;
  }

  double get cumulativeGpa {
    double totalPoints = _previousGpa * _previousCreditHours;
    int totalCredits = _previousCreditHours;

    for (var course in _courses) {
      totalPoints += (course.grade * course.creditHours);
      totalCredits += course.creditHours;
    }

    if (totalCredits == 0) return 0.0;
    return totalPoints / totalCredits;
  }

  void updatePreviousData(double gpa, int hours) {
    _previousGpa = gpa;
    _previousCreditHours = hours;
    _saveData();
    notifyListeners();
  }

  void addCourse(Course course) {
    _courses.add(course);
    _saveData();
    notifyListeners();
  }

  void removeCourse(String id) {
    _courses.removeWhere((course) => course.id == id);
    _saveData();
    notifyListeners();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    
    _previousGpa = prefs.getDouble('previousGpa') ?? 0.0;
    _previousCreditHours = prefs.getInt('previousCreditHours') ?? 0;
    
    final coursesJson = prefs.getString('courses');
    if (coursesJson != null) {
      final List<dynamic> decoded = jsonDecode(coursesJson);
      _courses.clear();
      _courses.addAll(decoded.map((item) => Course.fromMap(item)).toList());
    }
    notifyListeners();
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('previousGpa', _previousGpa);
    await prefs.setInt('previousCreditHours', _previousCreditHours);
    
    final coursesJson = jsonEncode(_courses.map((course) => course.toMap()).toList());
    await prefs.setString('courses', coursesJson);
  }
}
