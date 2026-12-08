import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../../core/constants/app_constants.dart';

class DatabaseHelper {
  DatabaseHelper({
    DatabaseFactory? factory,
    String? customPath,
  })  : _factoryOverride = factory,
        _customPathOverride = customPath;

  static final DatabaseHelper instance = DatabaseHelper();

  final DatabaseFactory? _factoryOverride;
  final String? _customPathOverride;
  Database? _database;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbFactory = _factoryOverride ?? databaseFactory;
    final dbPath = _customPathOverride ??
        p.join(await getDatabasesPath(), AppConstants.databaseName);

    return dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: AppConstants.databaseVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        name_ar TEXT,
        color_value INTEGER NOT NULL,
        icon_code INTEGER NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        due_date TEXT NOT NULL,
        due_time_minutes INTEGER,
        priority INTEGER NOT NULL DEFAULT 1,
        category_id INTEGER REFERENCES categories(id) ON DELETE SET NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        completed_at TEXT,
        has_reminder INTEGER NOT NULL DEFAULT 0,
        reminder_minutes_before INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE events (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        event_date TEXT NOT NULL,
        start_minutes INTEGER NOT NULL,
        end_minutes INTEGER NOT NULL,
        location TEXT NOT NULL DEFAULT '',
        has_reminder INTEGER NOT NULL DEFAULT 0,
        reminder_minutes_before INTEGER NOT NULL DEFAULT 15,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE habits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        icon_code INTEGER NOT NULL,
        color_value INTEGER NOT NULL,
        weekdays_mask TEXT NOT NULL,
        reminder_minutes INTEGER,
        has_reminder INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE habit_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        habit_id INTEGER NOT NULL REFERENCES habits(id) ON DELETE CASCADE,
        completed_date TEXT NOT NULL,
        completed_at TEXT NOT NULL,
        UNIQUE(habit_id, completed_date)
      )
    ''');

    await db.execute('CREATE INDEX idx_tasks_due_date ON tasks(due_date)');
    await db.execute(
      'CREATE INDEX idx_tasks_completed ON tasks(is_completed)',
    );
    await db.execute('CREATE INDEX idx_events_date ON events(event_date)');
    await db.execute(
      'CREATE INDEX idx_habit_logs_lookup ON habit_logs(habit_id, completed_date)',
    );

    await _seedDefaultCategories(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Reserved for future schema migrations.
  }

  Future<void> _seedDefaultCategories(DatabaseExecutor db) async {
    final now = DateTime.now().toIso8601String();
    final defaults = <Map<String, Object?>>[
      {
        'name': 'Study',
        'name_ar': 'الدراسة',
        'color_value': 0xFF7A4FFF,
        'icon_code': 0xe559,
        'is_default': 1,
        'created_at': now,
      },
      {
        'name': 'Work',
        'name_ar': 'العمل',
        'color_value': 0xFF38BDF8,
        'icon_code': 0xe57a,
        'is_default': 1,
        'created_at': now,
      },
      {
        'name': 'Personal',
        'name_ar': 'شخصي',
        'color_value': 0xFFEC4899,
        'icon_code': 0xe491,
        'is_default': 1,
        'created_at': now,
      },
      {
        'name': 'Health',
        'name_ar': 'الصحة',
        'color_value': 0xFF22C55E,
        'icon_code': 0xe25b,
        'is_default': 1,
        'created_at': now,
      },
      {
        'name': 'Errands',
        'name_ar': 'مهام يومية',
        'color_value': 0xFFF59E0B,
        'icon_code': 0xe59c,
        'is_default': 1,
        'created_at': now,
      },
    ];

    for (final cat in defaults) {
      await db.insert('categories', cat);
    }
  }

  Future<void> clearAllUserData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('habit_logs');
      await txn.delete('habits');
      await txn.delete('tasks');
      await txn.delete('events');
      await txn.delete('categories', where: 'is_default = 0');
      final existing = await txn.query('categories');
      if (existing.isEmpty) {
        await _seedDefaultCategories(txn);
      }
    });
  }

  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }
}
