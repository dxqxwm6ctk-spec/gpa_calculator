import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../providers/academic_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/gpa_circular_indicator.dart';

import '../screens/analytics_screen.dart';
import '../screens/add_course_screen.dart';
import '../screens/planner_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
      const _HomeView(),
      const AnalyticsScreen(),
      const PlannerScreen(),
      const _SettingsScreen(),
    ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddCourseScreen()),
              ),
              backgroundColor: AppTheme.primary,
              child: const Icon(Iconsax.add_copy, color: Colors.white),
            ).animate().scale(delay: 500.ms)
          : null,
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: 0.8),
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        backgroundColor: Colors.transparent,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: AppTheme.textSecondary,
        elevation: 0,
        items: const [
          BottomNavigationBarItem(icon: Icon(Iconsax.home_copy), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Iconsax.chart_copy), label: 'Analytics'),
          BottomNavigationBarItem(icon: Icon(Iconsax.calendar_2_copy), label: 'Planner'),
          BottomNavigationBarItem(icon: Icon(Iconsax.setting_2_copy), label: 'Settings'),
        ],
      ),
    );
  }
}

class _SettingsScreen extends StatelessWidget {
  const _SettingsScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Settings')),
      body: Consumer<AcademicProvider>(
        builder: (context, provider, child) {
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _buildHeader('Academic Profile'),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    _buildSettingTile(
                      'Previous GPA',
                      provider.previousGpa.toStringAsFixed(2),
                      Iconsax.user_copy,
                      () => _showEditPreviousData(context, provider),
                    ),
                    const Divider(color: Colors.white10),
                    _buildSettingTile(
                      'Previous Credits',
                      provider.previousCreditHours.toString(),
                      Iconsax.book_1_copy,
                      () => _showEditPreviousData(context, provider),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              _buildHeader('Danger Zone'),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.all(8),
                child: _buildSettingTile(
                  'Reset All Data',
                  'This action cannot be undone',
                  Iconsax.trash_copy,
                  () => _showResetDialog(context, provider),
                  isDestructive: true,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
    );
  }

  Widget _buildSettingTile(String title, String value, IconData icon, VoidCallback onTap, {bool isDestructive = false}) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (isDestructive ? Colors.redAccent : AppTheme.primary).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: isDestructive ? Colors.redAccent : AppTheme.primary, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(value, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      trailing: const Icon(Iconsax.arrow_right_3_copy, size: 16, color: AppTheme.textSecondary),
    );
  }

  void _showEditPreviousData(BuildContext context, AcademicProvider provider) {
    final gpaController = TextEditingController(text: provider.previousGpa.toString());
    final hoursController = TextEditingController(text: provider.previousCreditHours.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Academic Data'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: gpaController, decoration: const InputDecoration(labelText: 'Previous GPA'), keyboardType: TextInputType.number),
            TextField(controller: hoursController, decoration: const InputDecoration(labelText: 'Previous Credits'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final gpa = double.tryParse(gpaController.text) ?? 0.0;
              final hours = int.tryParse(hoursController.text) ?? 0;
              provider.updatePreviousAcademicData(gpa, hours);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context, AcademicProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset All Data?'),
        content: const Text('This will delete all your semesters, courses, and tasks forever.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await provider.resetData();
              if (!context.mounted) return;
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            child: const Text('Reset Everything'),
          ),
        ],
      ),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background Blobs
        Positioned(
          top: -100,
          right: -50,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.primary.withValues(alpha: 0.15),
            ),
          ).animate().fadeIn(duration: 1000.ms).scale(begin: const Offset(0.8, 0.8)),
        ),
        Positioned(
          bottom: 100,
          left: -100,
          child: Container(
            width: 400,
            height: 400,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.secondary.withValues(alpha: 0.1),
            ),
          ).animate().fadeIn(duration: 1500.ms).scale(begin: const Offset(0.5, 0.5)),
        ),
        SafeArea(
          child: Consumer<AcademicProvider>(
            builder: (context, provider, child) {
              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  _buildAppBar(),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CircularGpaIndicator(gpa: provider.cumulativeGpa)
                              .animate()
                              .fadeIn(duration: 600.ms)
                              .scale(delay: 200.ms),
                          const SizedBox(height: 24),
                          _buildAssistantCard(provider),
                          const SizedBox(height: 32),
                          _buildSummaryScroll(provider),
                          const SizedBox(height: 32),
                          _buildSectionHeader(context, 'Semesters', () {
                            _showAddSemesterDialog(context, provider);
                          }),
                          const SizedBox(height: 16),
                          _buildSemestersList(provider),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      floating: true,
      title: const Text(
        'Academy',
        style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
      ),
      actions: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Iconsax.notification_copy),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildSummaryScroll(AcademicProvider provider) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _buildSummaryCard('Credits', provider.totalCredits.toString(), Iconsax.book_1_copy),
          const SizedBox(width: 16),
          _buildSummaryCard('Semesters', provider.semesters.length.toString(), Iconsax.calendar_copy),
          const SizedBox(width: 16),
          _buildSummaryCard('Target', '${provider.currentGoal?.targetGpa ?? "N/A"}', Iconsax.flag_copy),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.1);
  }

  Widget _buildSummaryCard(String title, String value, IconData icon) {
    return GlassCard(
      width: 140,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.secondary, size: 24),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            title,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, VoidCallback onAdd) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        IconButton(
          onPressed: onAdd,
          icon: const Icon(Iconsax.add_square_copy, color: AppTheme.primary),
        ),
      ],
    );
  }

  Widget _buildSemestersList(AcademicProvider provider) {
    if (provider.semesters.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.only(top: 40),
          child: Text('No semesters added yet', style: TextStyle(color: AppTheme.textSecondary)),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.semesters.length,
      itemBuilder: (context, index) {
        final semester = provider.semesters[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: GlassCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      'S${index + 1}',
                      style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        semester.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        '${semester.courses.length} Courses • ${semester.totalHours} Credits',
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      semester.gpa.toStringAsFixed(2),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary),
                    ),
                    const Text(
                      'GPA',
                      style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddSemesterDialog(BuildContext context, AcademicProvider provider) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Semester'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Semester Name (e.g. Fall 2024)'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                provider.addSemester(controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Widget _buildAssistantCard(AcademicProvider provider) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.accent.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Iconsax.magic_star_copy, color: AppTheme.accent, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Academic Assistant',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.accent),
                ),
                Text(
                  provider.motivationalMessage,
                  style: const TextStyle(fontSize: 12, color: Colors.white, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1);
  }
}
