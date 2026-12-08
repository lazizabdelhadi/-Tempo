import '../database/database_helper.dart';
import '../models/task_model.dart';

abstract class TaskRepository {
  Future<List<TaskModel>> getAllTasks();
  Future<TaskModel> createTask(TaskModel task);
  Future<void> updateTask(TaskModel task);
  Future<void> deleteTask(int id);
  Future<void> toggleTaskCompletion(int id, bool isCompleted);
}

class SqliteTaskRepository implements TaskRepository {
  SqliteTaskRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  @override
  Future<List<TaskModel>> getAllTasks() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'tasks',
      orderBy:
          'is_completed ASC, due_date ASC, COALESCE(due_time_minutes, 1440) ASC, priority DESC',
    );
    return rows.map(TaskModel.fromMap).toList();
  }

  @override
  Future<TaskModel> createTask(TaskModel task) async {
    final db = await _dbHelper.database;
    final id = await db.insert('tasks', task.toMap());
    return task.copyWith(id: id);
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    if (task.id == null) {
      throw ArgumentError('Task id cannot be null when updating');
    }
    final db = await _dbHelper.database;
    await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[task.id],
    );
  }

  @override
  Future<void> deleteTask(int id) async {
    final db = await _dbHelper.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: <Object?>[id]);
  }

  @override
  Future<void> toggleTaskCompletion(int id, bool isCompleted) async {
    final db = await _dbHelper.database;
    final now = DateTime.now().toIso8601String();
    await db.update(
      'tasks',
      <String, Object?>{
        'is_completed': isCompleted ? 1 : 0,
        'completed_at': isCompleted ? now : null,
        'updated_at': now,
      },
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }
}
