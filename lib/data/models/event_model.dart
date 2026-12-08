import '../../core/utils/date_time_utils.dart';

class EventModel {
  const EventModel({
    this.id,
    required this.title,
    this.description = '',
    required this.eventDate,
    required this.startMinutes,
    required this.endMinutes,
    this.location = '',
    this.hasReminder = false,
    this.reminderMinutesBefore = 15,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String title;
  final String description;
  final DateTime eventDate;
  final int startMinutes;
  final int endMinutes;
  final String location;
  final bool hasReminder;
  final int reminderMinutesBefore;
  final DateTime createdAt;
  final DateTime updatedAt;

  DateTime get startDateTime => DateTime(
        eventDate.year,
        eventDate.month,
        eventDate.day,
        startMinutes ~/ 60,
        startMinutes % 60,
      );

  DateTime get endDateTime => DateTime(
        eventDate.year,
        eventDate.month,
        eventDate.day,
        endMinutes ~/ 60,
        endMinutes % 60,
      );

  DateTime? get reminderDateTime {
    if (!hasReminder) return null;
    return startDateTime.subtract(Duration(minutes: reminderMinutesBefore));
  }

  EventModel copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? eventDate,
    int? startMinutes,
    int? endMinutes,
    String? location,
    bool? hasReminder,
    int? reminderMinutesBefore,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      eventDate: eventDate ?? this.eventDate,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
      location: location ?? this.location,
      hasReminder: hasReminder ?? this.hasReminder,
      reminderMinutesBefore:
          reminderMinutesBefore ?? this.reminderMinutesBefore,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'event_date': DateTimeUtils.toIsoDate(eventDate),
      'start_minutes': startMinutes,
      'end_minutes': endMinutes,
      'location': location,
      'has_reminder': hasReminder ? 1 : 0,
      'reminder_minutes_before': reminderMinutesBefore,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory EventModel.fromMap(Map<String, Object?> map) {
    return EventModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: (map['description'] as String?) ?? '',
      eventDate: DateTimeUtils.fromIsoDate(map['event_date'] as String),
      startMinutes: map['start_minutes'] as int,
      endMinutes: map['end_minutes'] as int,
      location: (map['location'] as String?) ?? '',
      hasReminder: (map['has_reminder'] as int? ?? 0) == 1,
      reminderMinutesBefore: map['reminder_minutes_before'] as int? ?? 15,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
