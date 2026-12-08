import '../database/database_helper.dart';
import '../models/event_model.dart';

abstract class EventRepository {
  Future<List<EventModel>> getAllEvents();
  Future<EventModel> createEvent(EventModel event);
  Future<void> updateEvent(EventModel event);
  Future<void> deleteEvent(int id);
}

class SqliteEventRepository implements EventRepository {
  SqliteEventRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  @override
  Future<List<EventModel>> getAllEvents() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'events',
      orderBy: 'event_date ASC, start_minutes ASC',
    );
    return rows.map(EventModel.fromMap).toList();
  }

  @override
  Future<EventModel> createEvent(EventModel event) async {
    final db = await _dbHelper.database;
    final id = await db.insert('events', event.toMap());
    return event.copyWith(id: id);
  }

  @override
  Future<void> updateEvent(EventModel event) async {
    if (event.id == null) {
      throw ArgumentError('Event id cannot be null when updating');
    }
    final db = await _dbHelper.database;
    await db.update(
      'events',
      event.toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[event.id],
    );
  }

  @override
  Future<void> deleteEvent(int id) async {
    final db = await _dbHelper.database;
    await db.delete('events', where: 'id = ?', whereArgs: <Object?>[id]);
  }
}
