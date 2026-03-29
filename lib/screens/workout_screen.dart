import 'package:flutter/material.dart';
import '../main.dart';
import '../models/workout_models.dart';
import '../services/storage_service.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});
  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  int selectedDayIndex = DateTime.now().weekday - 1;
  late PageController _pageController;
  final List<String> weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  bool _isLoading = true;
  Map<int, List<CustomExercise>> weeklyWorkouts = {};

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: selectedDayIndex);
    _loadData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final data = await StorageService.loadWeeklyWorkouts();
    setState(() {
      weeklyWorkouts = data;
      _isLoading = false;
    });
  }

  Future<void> _saveWorkoutLog() async {
    await StorageService.saveWeeklyWorkouts(weeklyWorkouts);

    final snapshotExercises = weeklyWorkouts[selectedDayIndex]!.map((e) {
      return CustomExercise(
        name: e.name,
        sets: e.sets.map((s) => SetEntry(weight: s.weight, reps: s.reps)).toList(),
      );
    }).toList();

    final log = WorkoutHistoryLog(
      date: DateTime.now(),
      dayName: weekDays[selectedDayIndex],
      exercises: snapshotExercises,
    );

    await StorageService.logCompletedWorkout(log);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Workout saved!"),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _addExercise() {
    setState(() {
      weeklyWorkouts[selectedDayIndex]!.add(CustomExercise(name: "", sets: [SetEntry()]));
    });
    StorageService.saveWeeklyWorkouts(weeklyWorkouts);
  }

  void _removeExercise(int dayIndex, int index) {
    setState(() {
      weeklyWorkouts[dayIndex]!.removeAt(index);
    });
    StorageService.saveWeeklyWorkouts(weeklyWorkouts);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar.large(
                title: const Text("TRAIN", style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.check, size: 28),
                    onPressed: _saveWorkoutLog,
                    tooltip: "Save Workout",
                  ),
                  IconButton(
                    icon: Icon(themeNotifier.value == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
                    onPressed: () => themeNotifier.value = themeNotifier.value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              SliverToBoxAdapter(
                child: _buildWeekdaySelector(),
              ),
            ];
          },
          body: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() => selectedDayIndex = index);
            },
            itemCount: 7,
            itemBuilder: (context, dayIndex) {
              final workouts = weeklyWorkouts[dayIndex]!;
              if (workouts.isEmpty) {
                return const Center(child: Text("Rest day! \nOr tap + to add exercises.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)));
              }
              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 100, top: 16),
                itemCount: workouts.length,
                itemBuilder: (context, index) {
                  return _exerciseTile(index, dayIndex, workouts);
                },
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addExercise,
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Icon(Icons.add, color: Theme.of(context).colorScheme.onPrimaryContainer),
      ),
    );
  }

  Widget _buildWeekdaySelector() {
    return Container(
      height: 48,
      margin: const EdgeInsets.only(top: 8, bottom: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 7,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (context, index) {
          final isSelected = selectedDayIndex == index;
          return GestureDetector(
            onTap: () {
              _pageController.animateToPage(index, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isSelected ? Theme.of(context).colorScheme.primary : Colors.transparent,
                border: Border.all(
                  color: isSelected ? Colors.transparent : Colors.grey.withOpacity(0.3),
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              alignment: Alignment.center,
              child: Text(
                weekDays[index],
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Theme.of(context).colorScheme.onPrimary : Colors.grey,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _exerciseTile(int index, int dayIndex, List<CustomExercise> workoutsList) {
    if (index >= workoutsList.length) return const SizedBox.shrink();
    final ex = workoutsList[index];
    
    return Container(
      key: Key(ex.id),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: ex.name,
                    onChanged: (v) {
                      ex.name = v;
                      StorageService.saveWeeklyWorkouts(weeklyWorkouts);
                    },
                    decoration: const InputDecoration(
                      hintText: "Exercise Name", 
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                  onPressed: () => _removeExercise(dayIndex, index),
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Header for sets
            const Row(
              children: [
                SizedBox(width: 30, child: Text("Set", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold))),
                Expanded(child: Text("kg", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold))),
                SizedBox(width: 12),
                Expanded(child: Text("reps", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold))),
                SizedBox(width: 24),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Column(
                children: [
                  ...ex.sets.asMap().entries.map((entry) {
                    final setIndex = entry.key;
                    final setEntry = entry.value;
                    return Padding(
                      key: Key(setEntry.id),
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        children: [
                          Container(
                            width: 30,
                            alignment: Alignment.centerLeft,
                            child: Text("${setIndex + 1}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                          ),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                              child: TextFormField(
                                initialValue: setEntry.weight,
                                onChanged: (v) {
                                  setEntry.weight = v;
                                  StorageService.saveWeeklyWorkouts(weeklyWorkouts);
                                },
                                decoration: const InputDecoration(border: InputBorder.none, isDense: true, hintText: "-"),
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                              child: TextFormField(
                                initialValue: setEntry.reps,
                                onChanged: (v) {
                                  setEntry.reps = v;
                                  StorageService.saveWeeklyWorkouts(weeklyWorkouts);
                                },
                                decoration: const InputDecoration(border: InputBorder.none, isDense: true, hintText: "-"),
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            icon: const Icon(Icons.remove_circle, color: Colors.grey, size: 20),
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.all(4),
                            onPressed: () {
                              setState(() {
                                ex.sets.removeAt(setIndex);
                                if (ex.sets.isEmpty) ex.sets.add(SetEntry());
                                StorageService.saveWeeklyWorkouts(weeklyWorkouts);
                              });
                            },
                          )
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () {
                 setState(() => ex.sets.add(SetEntry()));
                 StorageService.saveWeeklyWorkouts(weeklyWorkouts);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: const Text("+ Add Set", style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}