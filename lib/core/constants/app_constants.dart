import 'package:material_ui/material_ui.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'Tempo';
  static const String appVersion = '1.0.0';
  static const String databaseName = 'tempo.db';
  static const int databaseVersion = 1;

  // Notification channels
  static const String taskChannelId = 'tempo_tasks_channel';
  static const String eventChannelId = 'tempo_events_channel';
  static const String habitChannelId = 'tempo_habits_channel';

  // Notification ID namespaces to avoid collisions
  static const int taskNotificationBaseId = 100000;
  static const int eventNotificationBaseId = 200000;
  static const int habitNotificationBaseId = 300000;

  // Curated icon codes for categories & habits (Material Icons codePoints)
  static const List<int> categoryIconCodes = <int>[
    0xe57a, // Icons.work_outline
    0xe559, // Icons.school_outlined
    0xe491, // Icons.person_outline
    0xe25b, // Icons.favorite_border
    0xe59c, // Icons.shopping_bag_outlined
    0xe2e4, // Icons.home_outlined
    0xe1b2, // Icons.code
    0xe3e7, // Icons.lightbulb_outline
  ];

  static const List<int> habitIconCodes = <int>[
    0xe559, // Icons.school_outlined (study)
    0xe3dd, // Icons.menu_book_outlined (read)
    0xe28d, // Icons.fitness_center (exercise)
    0xe798, // Icons.water_drop_outlined (water)
    0xe425, // Icons.self_improvement (mindfulness)
    0xe566, // Icons.directions_run (running)
    0xe3a4, // Icons.bedtime_outlined (sleep)
    0xe25b, // Icons.favorite_border (health)
    0xe1b2, // Icons.code (practice)
    0xe3c9, // Icons.edit_note (journaling)
  ];

  static const List<Color> accentPalette = <Color>[
    Color(0xFF7A4FFF),
    Color(0xFF38BDF8),
    Color(0xFF22C55E),
    Color(0xFFF59E0B),
    Color(0xFFEC4899),
    Color(0xFF14B8A6),
    Color(0xFFF97316),
    Color(0xFF6366F1),
  ];

  static IconData iconFromCode(int codePoint) {
    return switch (codePoint) {
      0xe57a => Icons.work_outline_rounded,
      0xe559 => Icons.school_outlined,
      0xe491 => Icons.person_outline_rounded,
      0xe25b => Icons.favorite_border_rounded,
      0xe59c => Icons.shopping_bag_outlined,
      0xe2e4 => Icons.home_outlined,
      0xe1b2 => Icons.code_rounded,
      0xe3e7 => Icons.lightbulb_outline_rounded,
      0xe3dd => Icons.menu_book_outlined,
      0xe28d => Icons.fitness_center_rounded,
      0xe798 => Icons.water_drop_outlined,
      0xe425 => Icons.self_improvement_rounded,
      0xe566 => Icons.directions_run_rounded,
      0xe3a4 => Icons.bedtime_outlined,
      0xe3c9 => Icons.edit_note_rounded,
      _ => Icons.label_outline_rounded,
    };
  }
}
