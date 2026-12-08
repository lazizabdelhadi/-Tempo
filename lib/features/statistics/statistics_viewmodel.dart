import 'package:material_ui/material_ui.dart';
import '../../data/models/event_model.dart';
import '../../data/models/habit_model.dart';
import '../../data/models/statistics_model.dart';
import '../../data/models/task_model.dart';
import '../../data/repositories/statistics_repository.dart';

class StatisticsViewModel extends ChangeNotifier {
  ProductivityStats _stats = StatisticsCalculator.compute(
    tasks: const <TaskModel>[],
    habits: const <HabitWithStats>[],
    events: const <EventModel>[],
  );

  ProductivityStats get stats => _stats;

  void updateFromData({
    required List<TaskModel> tasks,
    required List<HabitWithStats> habits,
    required List<EventModel> events,
    DateTime? referenceDate,
  }) {
    _stats = StatisticsCalculator.compute(
      tasks: tasks,
      habits: habits,
      events: events,
      referenceDate: referenceDate,
    );
    notifyListeners();
  }
}
