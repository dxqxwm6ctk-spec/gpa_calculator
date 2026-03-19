import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../models/course.dart';
import '../providers/academic_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.midnight,
      appBar: AppBar(
        title: const Text('Analytics', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Consumer<AcademicProvider>(
        builder: (context, provider, child) {
          if (provider.semesters.isEmpty) {
            return const Center(
              child: Text('Add semesters to see analytics', style: TextStyle(color: AppTheme.textSecondary)),
            );
          }

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'GPA Trend',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    _buildSimulationToggle(provider),
                  ],
                ).animate().fadeIn().slideX(),
                const SizedBox(height: 16),
                _buildGpaChart(provider),
                if (provider.isSimulationMode) ...[
                  const SizedBox(height: 32),
                   _buildSimulationSection(context, provider),
                ],
                const SizedBox(height: 32),
                _buildBadgesSection(provider),
                const SizedBox(height: 32),
                _buildGpaAdvisor(context, provider),
                const SizedBox(height: 32),
                const Text(
                  'Insights',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ).animate().fadeIn(delay: 400.ms).slideX(),
                const SizedBox(height: 16),
                _buildInsightsGrid(provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildGpaChart(AcademicProvider provider) {
    final spots = provider.semesters.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.gpa);
    }).toList();

    return GlassCard(
      height: 250,
      width: double.infinity,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              gradient: AppTheme.primaryGradient,
              barWidth: 6,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primary.withValues(alpha: 0.3),
                    AppTheme.primary.withValues(alpha: 0.0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms).scale();
  }

  Widget _buildInsightsGrid(AcademicProvider provider) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        _buildStatCard('Performance', 'High', Iconsax.medal_copy),
        _buildStatCard('Consistency', '88%', Iconsax.trend_up_copy),
        _buildStatCard('Rank', 'Top 5%', Iconsax.user_copy),
        _buildStatCard('Status', 'Regular', Iconsax.verify_copy),
      ],
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1);
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppTheme.primary, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(
            title,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildSimulationToggle(AcademicProvider provider) {
    return Row(
      children: [
        const Text('Simulation', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        const SizedBox(width: 8),
        Switch(
          value: provider.isSimulationMode,
          onChanged: (val) => provider.toggleSimulationMode(val),
          activeThumbColor: AppTheme.primary,
        ),
      ],
    );
  }

  Widget _buildGpaAdvisor(BuildContext context, AcademicProvider provider) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Iconsax.magic_star_copy, color: AppTheme.accent),
              const SizedBox(width: 12),
              const Text('GPA Advisor', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Set your target and see what grades you need to reach it.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Target GPA', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    const SizedBox(height: 4),
                    Text(
                      '${provider.currentGoal?.targetGpa ?? "0.0"}',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => _showSetGoalDialog(context, provider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.2),
                  foregroundColor: AppTheme.primary,
                  minimumSize: const Size(100, 40),
                ),
                child: const Text('Set Goal'),
              ),
            ],
          ),
          if (provider.currentGoal != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(color: Colors.white10),
            ),
            _buildPredictionResult(provider),
          ],
        ],
      ),
    ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.1);
  }

  Widget _buildPredictionResult(AcademicProvider provider) {
    // Assuming next 15 credits (a typical semester)
    final required = provider.predictRequiredGrade(provider.currentGoal!.targetGpa, 15);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'To reach your goal in the next 15 credits, you need an average of:',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 8),
        Text(
          required,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: required.contains('Impossible') ? Colors.redAccent : AppTheme.secondary,
          ),
        ),
      ],
    );
  }

  void _showSetGoalDialog(BuildContext context, AcademicProvider provider) {
    final controller = TextEditingController(text: provider.currentGoal?.targetGpa.toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Target GPA'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Target (e.g. 90.0)'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final target = double.tryParse(controller.text);
              if (target != null) {
                provider.setGoal(target);
                Navigator.pop(context);
              }
            },
            child: const Text('Save Goal'),
          ),
        ],
      ),
    );
  }

  Widget _buildSimulationSection(BuildContext context, AcademicProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('What-if Courses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextButton.icon(
              onPressed: () => _showAddSimulatedCourseDialog(context, provider),
              icon: const Icon(Iconsax.add_circle_copy, size: 20),
              label: const Text('Add'),
            ),
          ],
        ),
        if (provider.simulatedCourses.isEmpty)
          const Text('No simulated courses', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
        ...provider.simulatedCourses.map((c) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(child: Text(c.name, style: const TextStyle(fontSize: 14))),
                Text('${c.creditHours}h • ${c.grade}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
              ],
            ),
          ),
        )),
        if (provider.simulatedCourses.isNotEmpty)
          TextButton(
            onPressed: provider.clearSimulation,
            child: const Text('Clear Simulation', style: TextStyle(color: Colors.redAccent, fontSize: 12)),
          ),
      ],
    ).animate().fadeIn();
  }

  void _showAddSimulatedCourseDialog(BuildContext context, AcademicProvider provider) {
    final nameController = TextEditingController();
    final gradeController = TextEditingController();
    final hoursController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Simulate Course'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Course Name')),
            TextField(controller: hoursController, decoration: const InputDecoration(labelText: 'Credits'), keyboardType: TextInputType.number),
            TextField(controller: gradeController, decoration: const InputDecoration(labelText: 'Expected Grade'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final course = Course(
                id: DateTime.now().toString(),
                name: nameController.text,
                creditHours: int.tryParse(hoursController.text) ?? 3,
                grade: double.tryParse(gradeController.text) ?? 0.0,
              );
              provider.addSimulatedCourse(course);
              Navigator.pop(context);
            },
            child: const Text('Simulate'),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgesSection(AcademicProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Achievements', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildBadge('Scholar', Iconsax.medal_copy, provider.cumulativeGpa >= 90),
            _buildBadge('Goal Setter', Iconsax.flag_copy, provider.currentGoal != null),
            _buildBadge('Fast Starter', Iconsax.flash_copy, provider.semesters.isNotEmpty),
          ],
        ),
      ],
    );
  }

  Widget _buildBadge(String label, IconData icon, bool unlocked) {
    return Opacity(
      opacity: unlocked ? 1.0 : 0.3,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: unlocked ? AppTheme.accent.withOpacity(0.15) : Colors.white10,
              shape: BoxShape.circle,
              border: Border.all(color: unlocked ? AppTheme.accent : Colors.transparent),
            ),
            child: Icon(icon, color: unlocked ? AppTheme.accent : AppTheme.textSecondary, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
