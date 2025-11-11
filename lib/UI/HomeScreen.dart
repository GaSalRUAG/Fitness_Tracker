import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:fitness_tracker/data/storage/workout_exercise_storage.dart';
import 'package:fitness_tracker/data/storage/workout_session_storage.dart';
import 'package:fitness_tracker/logic/workout_plan_controller.dart';

import 'ProgressScreen.dart';
import 'WorkoutPlans.dart';
import 'WorkoutSession.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WorkoutPlanController _planController = WorkoutPlanController();
  final WorkoutExerciseStorage _exerciseStorage = WorkoutExerciseStorage();
  final WorkoutSessionStorage _sessionStorage = WorkoutSessionStorage();

  bool _isLoading = true;
  int _workoutCount = 0;
  int _exerciseCount = 0;
  int _sessionCount = 0;
  DateTime _now = DateTime.now();
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _loadStats();
    initializeDateFormatting('de_DE', null);
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _planController.dispose();
    super.dispose();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);

    await _planController.loadPlans();
    final plans = List.of(_planController.plans);

    int exerciseCount = 0;
    for (final plan in plans) {
      final planKey = plan.id ?? plan.title.hashCode;
      final exercises = await _exerciseStorage.loadExercises(planKey);
      exerciseCount += exercises.length;
    }

    final sessions = await _sessionStorage.loadSessions();

    if (!mounted) return;
    setState(() {
      _workoutCount = plans.length;
      _exerciseCount = exerciseCount;
      _sessionCount = sessions.length;
      _isLoading = false;
    });
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final Color startColor = color.withOpacity(0.9);
    final Color endColor = color.withOpacity(0.65);
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isCompact = constraints.maxWidth < 280;
        final double padding = isCompact ? 16 : 20;
        final double iconSize = isCompact ? 24 : 26;
        final double valueFontSize = isCompact ? 26 : 30;
        final double minHeight = isCompact ? 120 : 136;
        return Container(
          constraints: BoxConstraints(minHeight: minHeight),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [startColor, endColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.18),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.24),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.all(isCompact ? 6 : 8),
                child: Icon(icon, color: Colors.white, size: iconSize),
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: TextStyle(
                  fontSize: valueFontSize,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: isCompact ? 14 : 15,
                  color: Colors.white.withOpacity(0.85),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double spacing = 14;
        int columns = 1;
        if (constraints.maxWidth >= 840) {
          columns = 3;
        } else if (constraints.maxWidth >= 560) {
          columns = 2;
        }
        final double cardWidth = columns == 1
            ? constraints.maxWidth
            : (constraints.maxWidth - spacing * (columns - 1)) / columns;

        final stats = [
          _buildStatCard(
            title: 'Workouts',
            value: '$_workoutCount',
            icon: Icons.table_rows_rounded,
            color: Colors.teal,
          ),
          _buildStatCard(
            title: 'Übungen',
            value: '$_exerciseCount',
            icon: Icons.fitness_center,
            color: Colors.indigo,
          ),
          _buildStatCard(
            title: 'Sessions',
            value: '$_sessionCount',
            icon: Icons.check_circle_outline,
            color: Colors.deepOrange,
          ),
        ];

        return Wrap(
          alignment: columns == 1 ? WrapAlignment.center : WrapAlignment.start,
          spacing: spacing,
          runSpacing: spacing,
          children: stats
              .map(
                (card) => SizedBox(
                  width: cardWidth,
                  child: card,
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildDateCard() {
    final String dateString =
        DateFormat('EEEE, dd.MM.yyyy', 'de_DE').format(_now);
    final String timeString = DateFormat('HH:mm:ss').format(_now);
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isCompact = constraints.maxWidth < 360;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.teal.withOpacity(0.12),
                    ),
                    padding: EdgeInsets.all(isCompact ? 12 : 14),
                    child: Icon(Icons.calendar_today,
                        color: Colors.teal, size: isCompact ? 24 : 26),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dateString,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          timeString,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey.shade600,
                                    letterSpacing: 0.5,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  if (!isCompact)
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.black.withOpacity(0.04),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: const Text(
                        'Live',
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              if (isCompact) ...[
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.black.withOpacity(0.04),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: const Text(
                    'Live',
                    style: TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: color.withOpacity(0.12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.16),
              ),
              padding: const EdgeInsets.all(14),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.black54),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCards(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double spacing = 14;
        int columns = 1;
        if (constraints.maxWidth >= 720) {
          columns = 2;
        }
        final double cardWidth = columns == 1
            ? constraints.maxWidth
            : (constraints.maxWidth - spacing) / columns;

        final cards = [
          _buildActionCard(
            title: 'Fortschritt ansehen',
            subtitle: 'Behalte deine Entwicklung im Blick.',
            icon: Icons.show_chart_rounded,
            color: Colors.deepPurple,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProgressScreen()),
            ),
          ),
          _buildActionCard(
            title: 'Workouts planen',
            subtitle: 'Erstelle und verwalte deine Trainingspläne.',
            icon: Icons.event_available_rounded,
            color: Colors.orange,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WorkoutPlans()),
            ),
          ),
        ];

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards
              .map(
                (card) => SizedBox(
                  width: cardWidth,
                  child: card,
                ),
              )
              .toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitness Tracker'),
        actions: [
          IconButton(
            tooltip: 'Aktualisieren',
            icon: const Icon(Icons.refresh),
            onPressed: _loadStats,
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isWide = constraints.maxWidth > 920;
          final bool isTablet = constraints.maxWidth > 640;
          final EdgeInsets contentPadding = EdgeInsets.symmetric(
            horizontal: isWide
                ? (constraints.maxWidth - 880) / 2
                : isTablet
                    ? 32
                    : 20,
            vertical: isTablet ? 24 : 16,
          );

          Widget content;
          if (_isLoading) {
            content = const Center(child: CircularProgressIndicator());
          } else if (isWide) {
            content = Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildGreeting(context),
                      const SizedBox(height: 20),
                      _buildStatsSection(),
                      const SizedBox(height: 20),
                      _buildDateCard(),
                    ],
                  ),
                ),
                const SizedBox(width: 28),
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildActionCards(context),
                      const SizedBox(height: 24),
                      _buildStartWorkoutButton(context, isDense: true),
                    ],
                  ),
                ),
              ],
            );
          } else {
            content = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildGreeting(context),
                const SizedBox(height: 20),
                _buildStatsSection(),
                const SizedBox(height: 20),
                _buildDateCard(),
                const SizedBox(height: 20),
                _buildActionCards(context),
                const SizedBox(height: 24),
                _buildStartWorkoutButton(context, isDense: false),
              ],
            );
          }

          return RefreshIndicator(
            onRefresh: _loadStats,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: contentPadding,
                  sliver: SliverToBoxAdapter(child: content),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(height: isTablet ? 24 : 16),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildGreeting(BuildContext context) {
    return Text(
      'Hallo! 👋\nSchön, dass du wieder trainierst.',
      style: Theme.of(context)
          .textTheme
          .headlineSmall
          ?.copyWith(fontWeight: FontWeight.w600),
    );
  }

  Widget _buildStartWorkoutButton(BuildContext context, {required bool isDense}) {
    final bool isCompact = MediaQuery.of(context).size.width < 360 || isDense;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: double.infinity),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: isCompact ? 14 : 18),
          backgroundColor: Colors.teal,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const WorkoutSession()),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.play_arrow_rounded, size: 28),
            const SizedBox(width: 8),
            Text(
              'WORKOUT STARTEN',
              style: TextStyle(
                fontSize: isCompact ? 16 : 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
