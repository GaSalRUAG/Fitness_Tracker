import 'package:flutter/material.dart';

import 'package:fitness_tracker/data/models/exercise_set.dart';
import 'package:fitness_tracker/data/models/workout_plan.dart';
import 'package:fitness_tracker/data/storage/workout_exercise_storage.dart';
import 'package:fitness_tracker/logic/workout_plan_controller.dart';
import 'package:fitness_tracker/logic/workout_session_controller.dart';
import 'package:fitness_tracker/UI/ExerciseEditor.dart';
import 'package:fitness_tracker/UI/WorkoutPlans.dart';

class WorkoutSession extends StatefulWidget {
  const WorkoutSession({super.key});

  @override
  State<WorkoutSession> createState() => _WorkoutSessionState();
}

class _WorkoutSessionState extends State<WorkoutSession> {
  final WorkoutPlanController _planController = WorkoutPlanController();
  final WorkoutSessionController _sessionController =
  WorkoutSessionController();
  final WorkoutExerciseStorage _exerciseStorage = WorkoutExerciseStorage();

  final TextEditingController _actualRepsController =
  TextEditingController(text: '');
  final TextEditingController _actualWeightController =
  TextEditingController(text: '');
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _loadingPlans = true;
  bool _loadingExercises = false;
  List<WorkoutPlan> _plans = [];
  Map<int, int> _exerciseCounts = {};

  @override
  void initState() {
    super.initState();
    _sessionController.addListener(_onSessionChanged);
    _loadPlans();
  }

  @override
  void dispose() {
    _planController.dispose();
    _sessionController.removeListener(_onSessionChanged);
    _sessionController.dispose();
    _actualRepsController.dispose();
    _actualWeightController.dispose();
    super.dispose();
  }

  void _onSessionChanged() {
    if (!mounted) return;
    _prefillInputs();
    setState(() {});
  }

  Future<void> _loadPlans() async {
    await _planController.loadPlans();
    final plans = List<WorkoutPlan>.from(_planController.plans);
    final counts = <int, int>{};

    for (final plan in plans) {
      final planKey = plan.id ?? plan.title.hashCode;
      final exercises = await _exerciseStorage.loadExercises(planKey);
      counts[planKey] = exercises.length;
    }

    if (!mounted) return;
    setState(() {
      _plans = plans;
      _exerciseCounts = counts;
      _loadingPlans = false;
    });
  }

  Future<void> _startSession(WorkoutPlan plan) async {
    setState(() {
      _loadingExercises = true;
    });
    await _sessionController.startForPlan(plan);
    _prefillInputs();
    if (!mounted) return;
    setState(() {
      _loadingExercises = false;
    });
  }

  void _prefillInputs() {
    final currentSet = _sessionController.currentSet;
    if (currentSet != null) {
      _actualRepsController.text = '${currentSet.reps}';
      final plannedWeightLabel = '';
      _actualWeightController.text = plannedWeightLabel;
    } else {
      _actualRepsController.clear();
      _actualWeightController.clear();
    }
  }

  void _recordSet() {
    final currentSet = _sessionController.currentSet;
    if (currentSet == null) return;
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final actualReps = int.parse(_actualRepsController.text.trim());
    final weightText = _actualWeightController.text.trim();
    final actualWeight =
    weightText.isEmpty ? null : double.tryParse(weightText);

    _sessionController.recordSet(
      actualReps: actualReps,
      actualWeight: actualWeight,
    );
  }

  void _skipSet() {
    _sessionController.skipSet();
  }

  Future<void> _saveSession() async {
    await _sessionController.saveSession();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Workout gespeichert!'),
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final plan = _sessionController.plan;
    final exercises = _sessionController.exercises;
    final isFinished = _sessionController.isFinished;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          plan == null ? 'Workout auswählen' : 'Workout durchführen',
        ),
      ),
      body: _loadingPlans
          ? const Center(child: CircularProgressIndicator())
          : plan == null
          ? _buildPlanPicker()
          : _loadingExercises
          ? const Center(child: CircularProgressIndicator())
          : exercises.isEmpty
          ? _buildNoExercises(plan)
          : isFinished
          ? _buildSummary(plan)
          : _buildActiveSession(plan),
    );
  }

  Widget _buildPlanPicker() {
    if (_plans.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.info_outline, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                'Noch keine Workouts vorhanden',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              const Text(
                'Lege zuerst einen Trainingsplan an, bevor du eine Session startest.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WorkoutPlans()),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Workout anlegen'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPlans,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final plan = _plans[index];
          final planKey = plan.id ?? plan.title.hashCode;
          final exerciseCount = _exerciseCounts[planKey] ?? 0;
          return Card(
            elevation: 1,
            child: ListTile(
              title: Text(plan.title),
              subtitle: Text(
                '${_localizedDay(plan.dayOfWeek)} • '
                    '$exerciseCount Übung${exerciseCount == 1 ? '' : 'en'}',
              ),
              trailing: const Icon(Icons.play_arrow),
              onTap: () => _startSession(plan),
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemCount: _plans.length,
      ),
    );
  }

  Widget _buildNoExercises(WorkoutPlan plan) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.fitness_center, size: 72, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Keine Übungen gefunden',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'Füge zuerst Übungen hinzu, bevor du das Workout startest.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ExerciseEditor(plan: plan)),
                );
              },
              icon: const Icon(Icons.edit),
              label: const Text('Übungen bearbeiten'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveSession(WorkoutPlan plan) {
    final exercise = _sessionController.currentExercise;
    final set = _sessionController.currentSet;
    final totalExercises = _sessionController.exercises.length;
    final currentExerciseNumber = _sessionController.currentExerciseIndex + 1;
    final currentSetNumber = _sessionController.currentSetIndex + 1;
    final totalSetsInExercise = exercise?.sets.length ?? 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            plan.title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          if (exercise != null)
            Text(
              'Übung $currentExerciseNumber von $totalExercises',
              style: const TextStyle(color: Colors.grey),
            ),
          const SizedBox(height: 16),
          if (exercise != null)
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Satz $currentSetNumber von $totalSetsInExercise',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.teal,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (set != null) ...[
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          _infoChip(Icons.flag, '${set.reps} geplante Wdh'),
                          _infoChip(
                            Icons.timer,
                            set.restSeconds >= 60
                                ? '${(set.restSeconds / 60).toStringAsFixed(set.restSeconds % 60 == 0 ? 0 : 1)} min Pause'
                                : '${set.restSeconds} sek Pause',
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _actualRepsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Tatsächliche Wiederholungen',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final parsed = int.tryParse(value ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Bitte eine gültige Zahl eingeben';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _actualWeightController,
                  keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Verwendetes Gewicht (kg, optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _recordSet,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Satz speichern'),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: _skipSet,
                icon: const Icon(Icons.skip_next),
                tooltip: 'Satz überspringen',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(WorkoutPlan plan) {
    final completed = _sessionController.completedSets;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            plan.title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            '${completed.length} abgeschlossene Sätze',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.separated(
              itemBuilder: (context, index) {
                final entry = completed[index];
                return ListTile(
                  leading: CircleAvatar(
                    child: Text('${index + 1}'),
                  ),
                  title: Text(entry.exerciseName),
                  subtitle: Text(
                    '${entry.actualReps} Wdh • '
                        '${entry.actualWeight == null ? 'ohne Gewicht' : '${entry.actualWeight!.toStringAsFixed(1)} kg'}',
                  ),
                );
              },
              separatorBuilder: (_, __) => const Divider(),
              itemCount: completed.length,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _sessionController.isSaving ? null : _saveSession,
            icon: const Icon(Icons.save),
            label: Text(
              _sessionController.isSaving ? 'Speichere...' : 'Workout speichern',
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.teal.shade700),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: Colors.teal.shade900,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _localizedDay(String day) {
    switch (day) {
      case 'Monday':
        return 'Montag';
      case 'Tuesday':
        return 'Dienstag';
      case 'Wednesday':
        return 'Mittwoch';
      case 'Thursday':
        return 'Donnerstag';
      case 'Friday':
        return 'Freitag';
      case 'Saturday':
        return 'Samstag';
      case 'Sunday':
        return 'Sonntag';
      default:
        return day;
    }
  }
}

