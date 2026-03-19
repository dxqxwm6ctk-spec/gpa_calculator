import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';

import '../providers/academic_provider.dart';
import '../models/study_task.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Study Planner'),
        actions: [
           IconButton(
            onPressed: () => _showAddTaskDialog(context),
            icon: const Icon(Iconsax.add_circle_copy),
          ),
        ],
      ),
      body: Consumer<AcademicProvider>(
        builder: (context, provider, child) {
          final upcomingTasks = provider.tasks.where((t) => !t.isCompleted).toList()
            ..sort((a, b) => a.date.compareTo(b.date));
          final completedTasks = provider.tasks.where((t) => t.isCompleted).toList();

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              if (upcomingTasks.isEmpty && completedTasks.isEmpty)
                const SliverFillRemaining(
                  child: Center(
                    child: Text('No study tasks yet. Plan your success!', style: TextStyle(color: AppTheme.textSecondary)),
                  ),
                ),
              
              if (upcomingTasks.isNotEmpty) ...[
                 _buildSectionTitle('Upcoming'),
                _buildTaskList(upcomingTasks, provider),
              ],

              if (completedTasks.isNotEmpty) ...[
                 _buildSectionTitle('Completed'),
                _buildTaskList(completedTasks, provider, isCompleted: true),
              ],
              
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
        child: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
        ),
      ),
    );
  }

  Widget _buildTaskList(List<StudyTask> tasks, AcademicProvider provider, {bool isCompleted = false}) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final task = tasks[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Opacity(
                opacity: isCompleted ? 0.6 : 1.0,
                child: GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => provider.toggleTask(task.id),
                        icon: Icon(
                          isCompleted ? Iconsax.tick_circle_copy : Iconsax.record_copy,
                          color: isCompleted ? AppTheme.accent : AppTheme.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                decoration: isCompleted ? TextDecoration.lineThrough : null,
                              ),
                            ),
                            Text(
                              '${DateFormat('MMM dd').format(task.date)} • ${task.type}',
                              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => provider.removeTask(task.id),
                        icon: const Icon(Iconsax.trash_copy, size: 18, color: Colors.redAccent),
                      ),
                    ],
                  ),
                ),
              ),
            ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1);
          },
          childCount: tasks.length,
        ),
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    String selectedType = 'Study';
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Task Title'),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              DropdownButton<String>(
                value: selectedType,
                isExpanded: true,
                items: ['Study', 'Exam', 'Assignment'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (val) => setState(() => selectedType = val!),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text(DateFormat('MMM dd, yyyy').format(selectedDate)),
                trailing: const Icon(Iconsax.calendar_copy),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) setState(() => selectedDate = picked);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  Provider.of<AcademicProvider>(context, listen: false)
                      .addTask(titleController.text, selectedDate, selectedType);
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}
