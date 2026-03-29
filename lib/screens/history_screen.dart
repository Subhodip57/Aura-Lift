import 'package:flutter/material.dart';
import '../models/workout_models.dart';
import '../services/storage_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _isLoading = true;
  List<WorkoutHistoryLog> _historyLogs = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final logs = await StorageService.loadHistoryLogs();
    setState(() {
      _historyLogs = logs;
      _isLoading = false;
    });
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year} at ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: const Text("HISTORY", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 32, letterSpacing: 1.2)),
            ),
            Expanded(
              child: _historyLogs.isEmpty 
              ? const Center(
                  child: Text(
                    "No workouts logged yet.\nComplete a session and hit save!",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  )
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: _historyLogs.length,
                  itemBuilder: (context, index) {
                    final log = _historyLogs[index];
                    
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.withOpacity(0.2)),
                      ),
                      child: Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          iconColor: Theme.of(context).colorScheme.primary,
                          textColor: Theme.of(context).colorScheme.primary,
                          shape: const Border(),
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                            child: const Icon(Icons.fitness_center, color: Colors.blueAccent, size: 20),
                          ),
                          title: Text("${log.dayName} Workout", style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(_formatDate(log.date), style: const TextStyle(color: Colors.grey, fontSize: 13)),
                          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          children: log.exercises.map((ex) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(ex.name.isEmpty ? "Unnamed" : ex.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text("${ex.sets.length} sets", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  )
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  },
                ),
            ),
          ],
        ),
      ),
    );
  }
}
