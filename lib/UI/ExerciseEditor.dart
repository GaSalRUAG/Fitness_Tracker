import 'package:flutter/material.dart';

import 'package:fitness_tracker/data/models/exercise_set.dart';
import 'package:fitness_tracker/data/models/workout_exercise.dart';
import 'package:fitness_tracker/data/models/workout_plan.dart';
import 'package:fitness_tracker/logic/workout_exercise_controller.dart';

class _SetRowData {
  _SetRowData({
    this.id,
    int reps = 12,
    int restSeconds = 60,
    double? weightKg,
  })  : repsController = TextEditingController(text: '$reps'),
        restController = TextEditingController(text: '$restSeconds'),
        weightController = TextEditingController(
          text: weightKg == null ? '' : weightKg.toStringAsFixed(1),
        );

  _SetRowData.fromExisting(_SetRowData? existing)
      : this(
    id: existing?.id,
    reps: existing == null
        ? 12
        : int.tryParse(existing.repsController.text) ?? 12,
    restSeconds: existing == null
        ? 60
        : int.tryParse(existing.restController.text) ?? 60,
    weightKg: existing == null
        ? null
        : double.tryParse(existing.weightController.text),
  );

  final int? id;
  final TextEditingController repsController;
  final TextEditingController restController;
  final TextEditingController weightController;
}

class ExerciseEditor extends StatefulWidget {
  const ExerciseEditor({super.key, required this.plan});

  final WorkoutPlan plan;

  @override
  State<ExerciseEditor> createState() => _ExerciseEditorState();
}

class _ExerciseEditorState extends State<ExerciseEditor> {
  late final WorkoutExerciseController _controller;
  late final VoidCallback _listener;
  bool _isLoading = true;

  static const _exerciseSuggestions = <String>[
    'Bankdrücken',
    'Kniebeugen',
    'Kreuzheben',
    'Schulterdrücken',
    'Klimmzüge',
    'Dips',
    'Ausfallschritte',
    'Rudern',
    'Bauch-Crunches',
  ];

  int get _planStorageId => widget.plan.id ?? widget.plan.title.hashCode;

  @override
  void initState() {
    super.initState();
    _controller = WorkoutExerciseController(planId: _planStorageId);
    _listener = () {
      if (!mounted) return;
      setState(() {});
    };
    _controller.addListener(_listener);
    _controller.loadExercises().whenComplete(() {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_listener);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openExerciseForm({WorkoutExercise? exercise}) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: exercise?.name ?? '');

    List<_SetRowData> setRows = [];

    void addRow({_SetRowData? fromExisting}) {
      setRows.add(_SetRowData.fromExisting(fromExisting));
    }

    if (exercise != null && exercise.sets.isNotEmpty) {
      for (final set in exercise.sets) {
        setRows.add(
          _SetRowData(
            id: set.id,
            reps: set.reps,
            restSeconds: set.restSeconds,
            weightKg: set.weightKg,
          ),
        );
      }
    }

    if (setRows.isEmpty) {
      addRow();
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              exercise == null
                                  ? Icons.add_circle_outline
                                  : Icons.edit_note,
                              color: Colors.teal,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              exercise == null
                                  ? 'Neue Übung hinzufügen'
                                  : 'Übung bearbeiten',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: nameController,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Übungsname',
                            hintText: 'z.B. Bankdrücken',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Bitte einen Namen eingeben';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _exerciseSuggestions.map((suggestion) {
                            final isSelected =
                                nameController.text.trim() == suggestion;
                            return ChoiceChip(
                              label: Text(suggestion),
                              selected: isSelected,
                              onSelected: (_) {
                                setSheetState(() {
                                  nameController
                                    ..text = suggestion
                                    ..selection = TextSelection.fromPosition(
                                      TextPosition(offset: suggestion.length),
                                    );
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        Column(
                          children: [
                            for (int index = 0; index < setRows.length; index++)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey.shade300),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('Satz ${index + 1}',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w600)),
                                          if (setRows.length > 1)
                                            IconButton(
                                              icon: const Icon(Icons.delete_outline),
                                              color: Colors.red.shade400,
                                              tooltip: 'Satz entfernen',
                                              onPressed: () {
                                                setSheetState(() {
                                                  final row = setRows.removeAt(index);
                                                  row.repsController.dispose();
                                                  row.restController.dispose();
                                                  row.weightController.dispose();
                                                });
                                              },
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextFormField(
                                              controller: setRows[index].repsController,
                                              keyboardType: TextInputType.number,
                                              decoration: const InputDecoration(
                                                labelText: 'Wiederholungen',
                                                border: OutlineInputBorder(),
                                              ),
                                              validator: (value) {
                                                final parsed = int.tryParse(value ?? '');
                                                if (parsed == null || parsed <= 0) {
                                                  return 'Ungültig';
                                                }
                                                return null;
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: TextFormField(
                                              controller: setRows[index].restController,
                                              keyboardType: TextInputType.number,
                                              decoration: const InputDecoration(
                                                labelText: 'Pause (Sekunden)',
                                                border: OutlineInputBorder(),
                                              ),
                                              validator: (value) {
                                                final parsed = int.tryParse(value ?? '');
                                                if (parsed == null || parsed < 0) {
                                                  return 'Ungültig';
                                                }
                                                return null;
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      TextFormField(
                                        controller: setRows[index].weightController,
                                        keyboardType:
                                        const TextInputType.numberWithOptions(decimal: true),
                                        decoration: const InputDecoration(
                                          labelText: 'Gewicht (kg – optional)',
                                          border: OutlineInputBorder(),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () {
                                  setSheetState(() => addRow());
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Satz hinzufügen'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.of(sheetContext).pop(),
                              child: const Text('Abbrechen'),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.save),
                              onPressed: () async {
                                if (!formKey.currentState!.validate()) {
                                  return;
                                }

                                final name = nameController.text.trim();
                                final setDetails = <ExerciseSet>[];

                                for (var i = 0; i < setRows.length; i++) {
                                  final row = setRows[i];
                                  final reps = int.tryParse(
                                      row.repsController.text.trim()) ??
                                      0;
                                  final rest = int.tryParse(
                                      row.restController.text.trim()) ??
                                      -1;
                                  if (reps <= 0 || rest < 0) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Bitte gültige Wiederholungen und Pausen für alle Sätze eintragen.'),
                                      ),
                                    );
                                    return;
                                  }
                                  final weight = row.weightController.text.trim();
                                  final weightValue =
                                  weight.isEmpty ? null : double.tryParse(weight);
                                  final setId = row.id ??
                                      DateTime.now()
                                          .add(Duration(milliseconds: i))
                                          .millisecondsSinceEpoch;
                                  setDetails.add(
                                    ExerciseSet(
                                      id: setId,
                                      reps: reps,
                                      restSeconds: rest,
                                      weightKg: weightValue,
                                    ),
                                  );
                                }

                                if (setDetails.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content:
                                      Text('Bitte mindestens einen Satz hinzufügen.'),
                                    ),
                                  );
                                  return;
                                }

                                if (exercise == null) {
                                  await _controller.addExercise(
                                    name: name,
                                    setDetails: setDetails,
                                  );
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Übung "$name" hinzugefügt',
                                        ),
                                      ),
                                    );
                                  }
                                } else {
                                  await _controller.updateExercise(
                                    exercise.copyWith(
                                      name: name,
                                      sets: setDetails,
                                    ),
                                  );
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Übung "$name" aktualisiert',
                                        ),
                                      ),
                                    );
                                  }
                                }

                                if (mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                              },
                              label:
                              const Text('Speichern', style: TextStyle(fontSize: 16)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );

    // Controller werden bewusst nicht explizit disposed, um Race Conditions
    // mit auslaufenden Bottom-Sheet-Animationen zu vermeiden.
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.pending_actions, size: 72, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text(
              'Noch keine Übungen gespeichert',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'Lege deine erste Übung mit Sätzen, Wiederholungen und Pausen an.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              onPressed: () => _openExerciseForm(),
              label: const Text('Übung hinzufügen'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseTile(WorkoutExercise exercise) {
    return Dismissible(
      key: ValueKey(exercise.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Übung löschen?'),
            content: Text(
                'Möchtest du "${exercise.name}" wirklich entfernen?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Abbrechen'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Löschen'),
              ),
            ],
          ),
        ) ??
            false;
      },
      onDismissed: (_) async {
        await _controller.deleteExercise(exercise.id);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Übung "${exercise.name}" entfernt.')),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 2,
        child: ListTile(
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          title: Text(
            exercise.name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _buildInfoChip(Icons.repeat, '${exercise.totalSets} Sätze'),
                    _buildInfoChip(Icons.fitness_center,
                        '${exercise.totalReps} Gesamt-Wdh.'),
                  ],
                ),
                const SizedBox(height: 8),
                ...exercise.sets.asMap().entries.map(
                      (entry) {
                    final idx = entry.key + 1;
                    final set = entry.value;
                    final restLabel = set.restSeconds >= 60
                        ? '${(set.restSeconds / 60).toStringAsFixed(set.restSeconds % 60 == 0 ? 0 : 1)} Min'
                        : '${set.restSeconds} Sek';
                    final weightLabel = set.weightKg == null
                        ? ''
                        : ' • ${set.weightKg!.toStringAsFixed(1)} kg';
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        'Satz $idx: ${set.reps} Wdh • Pause $restLabel$weightLabel',
                        style: const TextStyle(fontSize: 13),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.edit, color: Colors.teal),
            onPressed: () => _openExerciseForm(exercise: exercise),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.teal.shade700),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Colors.teal.shade900,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff8f9fb),
      appBar: AppBar(
        elevation: 2,
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        title: Text(
          'Übungen – ${widget.plan.title}',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: Color(0xff000000),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xff212435)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openExerciseForm(),
        icon: const Icon(Icons.add),
        label: const Text('Übung'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _controller.loadExercises,
        child: _controller.exercises.isEmpty
            ? ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 60),
            _buildEmptyState(),
          ],
        )
            : ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: 16),
          itemCount: _controller.exercises.length,
          itemBuilder: (context, index) {
            final exercise = _controller.exercises[index];
            return _buildExerciseTile(exercise);
          },
        ),
      ),
    );
  }
}

