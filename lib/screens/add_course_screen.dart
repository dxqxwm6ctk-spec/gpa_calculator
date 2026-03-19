import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/course.dart';
import '../providers/academic_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class AddCourseScreen extends StatefulWidget {
  final String? initialSemesterId;
  const AddCourseScreen({super.key, this.initialSemesterId});

  @override
  State<AddCourseScreen> createState() => _AddCourseScreenState();
}

class _AddCourseScreenState extends State<AddCourseScreen> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  int _creditHours = 3;
  double _grade = 0.0;
  String? _selectedSemesterId;

  @override
  void initState() {
    super.initState();
    _selectedSemesterId = widget.initialSemesterId;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.midnight,
      appBar: AppBar(
        title: const Text('Add Course', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Consumer<AcademicProvider>(
        builder: (context, provider, child) {
          if (provider.semesters.isEmpty) {
            return const Center(child: Text('Create a semester first'));
          }

          _selectedSemesterId ??= provider.semesters.first.id;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                   _buildFieldLabel('Course Name'),
                  GlassCard(
                    padding: EdgeInsets.zero,
                    child: TextFormField(
                      decoration: _inputDecoration('e.g. Computer Science 101'),
                      style: const TextStyle(color: Colors.white),
                      validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                      onSaved: (value) => _name = value!,
                    ),
                  ).animate().fadeIn().slideY(begin: 0.1),
                  const SizedBox(height: 24),
                  
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('Credits'),
                            GlassCard(
                              padding: EdgeInsets.zero,
                              child: TextFormField(
                                initialValue: '3',
                                keyboardType: TextInputType.number,
                                decoration: _inputDecoration('3'),
                                validator: (value) => int.tryParse(value ?? '') == null ? 'Invalid' : null,
                                onSaved: (value) => _creditHours = int.parse(value!),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel('Grade (0-100)'),
                            GlassCard(
                              padding: EdgeInsets.zero,
                              child: TextFormField(
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: _inputDecoration('95.0'),
                                validator: (value) {
                                  final n = double.tryParse(value ?? '');
                                  if (n == null || n < 0 || n > 100) return '0-100';
                                  return null;
                                },
                                onSaved: (value) => _grade = double.parse(value!),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
                  const SizedBox(height: 24),

                  _buildFieldLabel('Semester'),
                  GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedSemesterId,
                        isExpanded: true,
                        dropdownColor: AppTheme.surface,
                        items: provider.semesters.map((s) {
                          return DropdownMenuItem(
                            value: s.id,
                            child: Text(s.name, style: const TextStyle(color: Colors.white)),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => _selectedSemesterId = val),
                      ),
                    ),
                  ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
                  
                  const SizedBox(height: 48),
                  
                  ElevatedButton(
                    onPressed: () => _submit(provider),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      backgroundColor: AppTheme.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Save Course', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ).animate().fadeIn(delay: 600.ms).scale(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: AppTheme.textSecondary.withValues(alpha: 0.5)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: InputBorder.none,
      errorStyle: const TextStyle(height: 0),
    );
  }

  void _submit(AcademicProvider provider) {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final course = Course(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _name,
        creditHours: _creditHours,
        grade: _grade,
      );
      provider.addCourseToSemester(_selectedSemesterId!, course);
      Navigator.pop(context);
    }
  }
}
