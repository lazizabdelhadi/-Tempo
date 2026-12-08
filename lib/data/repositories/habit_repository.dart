import 'package:sqflite/sqflite.dart';
import '../../core/utils/date_time_utils.dart';
import '../database/database_helper.dart';
import '../models/habit_model.dart';

abstract class HabitRepository {
  Future<List<HabitWithStats>> getAllHabitsWithStats({DateTime? referenceDate});
  Future<HabitModel> createHabit(HabitModel habit);
  Future<void> updateHabit(HabitModel habit);
  Future<void> deleteHabit(int id);
  Future<void> setHabitCompletedOn(int habitId, DateTime date, bool completed);
}

class SqliteHabitRepository implements HabitRepository {
  SqliteHabitRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  @override
  Future<List<HabitWithStats>> getAllHabitsWithStats({
    DateTime? referenceDate,
  }) async {
    final db = await _dbHelper.database;
    final now = DateTimeUtils.dateOnly(referenceDate ?? DateTime.now());
    final habitRows = await db.query('habits', orderBy: 'created_at ASC');
    final logRows = await db.query('habit_logs');

    final logsByHabit = <int, Set<String>>{};
    for (final row in logRows) {
      final habitId = row['habit_id'] as int;
      final completedDate = row['completed_date'] as String;
      logsByHabit.putIfAbsent(habitId, () => <String>{}).add(completedDate);
    }

    final weekDays = DateTimeUtils.weekDaysFor(now);

    return habitRows.map((row) {
      final habit = HabitModel.fromMap(row);
      final completedDates = logsByHabit[habit.id] ?? <String>{};
      final streaks = HabitStreakCalculator.computeStreaks(
        weekdays: habit.weekdays,
        completedDateKeys: completedDates,
        referenceDate: now,
      );

      int weeklyScheduled = 0;
      int weeklyCompleted = 0;
      for (final day in weekDays) {
        if (habit.isScheduledOn(day)) {
          weeklyScheduled++;
          if (completedDates.contains(DateTimeUtils.toIsoDate(day))) {
            weeklyCompleted++;
          }
        }
      }

      return HabitWithStats(
        habit: habit,
        completedDateKeys: completedDates,
        currentStreak: streaks.current,
        longestStreak: streaks.longest,
        weeklyCompletedCount: weeklyCompleted,
        weeklyScheduledCount: weeklyScheduled,
      );
    }).toList();
  }

  @override
  Future<HabitModel> createHabit(HabitModel habit) async {
    final db = await _dbHelper.database;
    final id = await db.insert('habits', habit.toMap());
    return habit.copyWith(id: id);
  }

  @override
  Future<void> updateHabit(HabitModel habit) async {
    if (habit.id == null) {
      throw ArgumentError('Habit id cannot be null when updating');
    }
    final db = await _dbHelper.database;
    await db.update(
      'habits',
      habit.toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[habit.id],
    );
  }

  @override
  Future<void> deleteHabit(int id) async {
    final db = await _dbHelper.database;
    await db.delete('habits', where: 'id = ?', whereArgs: <Object?>[id]);
  }

  @override
  Future<void> setHabitCompletedOn(
    int habitId,
    DateTime date,
    bool completed,
  ) async {
    final db = await _dbHelper.database;
    final dateKey = DateTimeUtils.toIsoDate(date);
    if (completed) {
      await db.insert(
        'habit_logs',
        <String, Object?>{
          'habit_id': habitId,
          'completed_date': dateKey,
          'completed_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    } else {
      await db.delete(
        'habit_logs',
        where: 'habit_id = ? AND completed_date = ?',
        whereArgs: <Object?>[habitId, dateKey],
      );
    }
  }
}
