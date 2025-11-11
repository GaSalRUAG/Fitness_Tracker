import 'package:day_picker/day_picker.dart';
import 'package:flutter/material.dart';

import 'ExerciseEditor.dart';
import '../logic/workout_plan_controller.dart';
import '../data/storage/workout_exercise_storage.dart';

class WorkoutPlans extends StatefulWidget {
  const WorkoutPlans({super.key});

  @override
  State<WorkoutPlans> createState() => _WorkoutPlansState();
}

class _WorkoutPlansState extends State<WorkoutPlans> {
  final WorkoutPlanController _controller = WorkoutPlanController();
  final WorkoutExerciseStorage _exerciseStorage = WorkoutExerciseStorage();
  final TextEditingController _workoutNameController =
  TextEditingController();

  final List<DayInWeek> _days = [
    DayInWeek('Mo', dayKey: 'Monday'),
    DayInWeek('Di', dayKey: 'Tuesday'),
    DayInWeek('Mi', dayKey: 'Wednesday'),
    DayInWeek('Do', dayKey: 'Thursday'),
    DayInWeek('Fr', dayKey: 'Friday'),
    DayInWeek('Sa', dayKey: 'Saturday'),
    DayInWeek('So', dayKey: 'Sunday'),
  ];

  String? _selectedDay;
  late final VoidCallback _controllerListener;
  late final VoidCallback _exerciseStorageListener;
  bool _isLoading = true;
  Map<int, WorkoutExerciseSummary> _planSummaries = {};

  @override
  void initState() {
    super.initState();
    _controllerListener = () {
      if (!mounted) return;
      _loadSummaries();
      setState(() {});
    };
    _exerciseStorageListener = () {
      if (!mounted) return;
      _loadSummaries();
      setState(() {});
    };

    _controller.addListener(_controllerListener);
    _exerciseStorage.addListener(_exerciseStorageListener);

    _controller.loadPlans().whenComplete(() {
      if (!mounted) return;
      _loadSummaries().whenComplete(() {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
      });
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_controllerListener);
    _controller.dispose();
    _exerciseStorage.removeListener(_exerciseStorageListener);
    _workoutNameController.dispose();
    super.dispose();
  }

  Future<void> _loadSummaries() async {
    final Map<int, WorkoutExerciseSummary> newSummaries = {};
    for (final plan in _controller.plans) {
      final planId = plan.id ?? plan.title.hashCode;
      newSummaries[planId] = await _exerciseStorage.loadSummary(planId);
    }
    if (mounted) {
      setState(() {
        _planSummaries = newSummaries;
      });
    }
  }

  void _selectOnlyOne(String selectedKey) {
    for (final day in _days) {
      day.isSelected = day.dayKey == selectedKey;
    }
    _selectedDay = selectedKey;
    setState(() {});
  }

  void _resetDaySelection() {
    for (final day in _days) {
      day.isSelected = false;
    }
    _selectedDay = null;
  }

  Future<void> _openCreateDialog() async {
    if (mounted) {
      setState(() {
        _workoutNameController.clear();
        _resetDaySelection();
      });
    }

    final messenger = ScaffoldMessenger.of(context);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          scrollable: true,
          title: const Text('Workout erstellen'),
          content: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _workoutNameController,
                  decoration: const InputDecoration(
                    labelText: 'Workout-Name',
                    icon: Icon(Icons.fitness_center),
                  ),
                ),
                const SizedBox(height: 20),
                SelectWeekDays(
                  days: _days,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  border: false,
                  boxDecoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(30.0),
                  ),
                  onSelect: (selectedDays) {
                    if (selectedDays.isNotEmpty) {
                      _selectOnlyOne(selectedDays.last);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Abbrechen'),
            ),
            ElevatedButton(
              onPressed: () async {
                FocusScope.of(dialogContext).unfocus();
                final title = _workoutNameController.text.trim();
                final day = _selectedDay;

                if (title.isEmpty) {
                  messenger.showSnackBar(
                    const SnackBar(
                      content:
                      Text('Bitte einen Namen für das Workout eingeben.'),
                    ),
                  );
                  return;
                }

                if (day == null) {
                  messenger.showSnackBar(
                    const SnackBar(
                      content:
                      Text('Bitte einen Wochentag auswählen.'),
                    ),
                  );
                  return;
                }

                final created =
                await _controller.addWorkoutPlan(title, day);
                if (!created) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                          'Ein Workout mit dem Namen "$title" existiert bereits.'),
                    ),
                  );
                  return;
                }

                Navigator.of(dialogContext).pop();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('Workout "$title" wurde gespeichert.'),
                  ),
                );

                if (!mounted) return;
                setState(() {
                  _workoutNameController.clear();
                  _resetDaySelection();
                });
              },
              child: const Text('Speichern'),
            ),
          ],
        );
      },
    );
  }

  String _localizedDay(String dayKey) {
    switch (dayKey) {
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
        return dayKey;
    }
  }

  String _formatRest(int totalSeconds) {
    if (totalSeconds == 0) return '0 Sek Pause';
    if (totalSeconds < 60) return '$totalSeconds Sek Pause';
    final minutes = totalSeconds / 60;
    return '${minutes.toStringAsFixed(minutes % 1 == 0 ? 0 : 1)} Min Pause';
  }

  Widget _buildEmptyState() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.self_improvement, size: 48, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'Noch keine Workouts gespeichert',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Text(
              'Lege dein erstes Workout an, um deinen Trainingsplan aufzubauen.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanTile(plan) {
    final dismissKey = plan.id ?? plan.title.hashCode;
    final summary = _planSummaries[dismissKey];

    return Dismissible(
      key: ValueKey(dismissKey),
      direction: DismissDirection.endToStart,
      background: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) async {
        await _controller.deleteWorkoutPlan(plan.id);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Workout "${plan.title}" wurde gelöscht.'),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: ListTile(
          title: Text(plan.title),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tag: ${_localizedDay(plan.dayOfWeek)}'),
              const SizedBox(height: 4),
              Text(
                summary == null || summary.exerciseCount == 0
                    ? 'Noch keine Übungen angelegt'
                    : '${summary.exerciseCount} Übung${summary.exerciseCount == 1 ? '' : 'en'} • '
                    '${summary.totalSets} Satz${summary.totalSets == 1 ? '' : 'sätze'} • '
                    '${_formatRest(summary.totalRestSeconds)}',
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
          trailing: const Icon(Icons.arrow_forward_ios),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ExerciseEditor(plan: plan),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCreateButton() {
    return Center(
      child: ElevatedButton.icon(
        onPressed: _openCreateDialog,
        icon: const Icon(Icons.add),
        label: const Text('Workout erstellen'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffebebeb),
      appBar: AppBar(
        elevation: 3,
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xffffffff),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
        ),
        title: const Text(
          'Workoutpläne',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontStyle: FontStyle.normal,
            fontSize: 21,
            color: Color(0xff000000),
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Color(0xff212435),
            size: 24,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _controller.loadPlans,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (_controller.plans.isEmpty)
              _buildEmptyState()
            else
              ..._controller.plans.map(_buildPlanTile),
            const SizedBox(height: 24),
            _buildCreateButton(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}