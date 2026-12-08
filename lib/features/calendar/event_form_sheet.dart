import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/event_model.dart';
import 'calendar_viewmodel.dart';

Future<void> showEventFormSheet(
  BuildContext context, {
  EventModel? existingEvent,
  DateTime? initialDate,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => EventFormSheet(
      existingEvent: existingEvent,
      initialDate: initialDate,
    ),
  );
}

class EventFormSheet extends StatefulWidget {
  const EventFormSheet({
    super.key,
    this.existingEvent,
    this.initialDate,
  });

  final EventModel? existingEvent;
  final DateTime? initialDate;

  @override
  State<EventFormSheet> createState() => _EventFormSheetState();
}

class _EventFormSheetState extends State<EventFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;

  late DateTime _eventDate;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late bool _hasReminder;
  late int _reminderMinutesBefore;
  String? _timeError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final event = widget.existingEvent;
    _titleController = TextEditingController(text: event?.title ?? '');
    _descriptionController =
        TextEditingController(text: event?.description ?? '');
    _locationController = TextEditingController(text: event?.location ?? '');
    _eventDate = event?.eventDate ??
        DateTimeUtils.dateOnly(widget.initialDate ?? DateTime.now());
    _startTime = event != null
        ? DateTimeUtils.fromMinutes(event.startMinutes)
        : const TimeOfDay(hour: 10, minute: 0);
    _endTime = event != null
        ? DateTimeUtils.fromMinutes(event.endMinutes)
        : const TimeOfDay(hour: 11, minute: 0);
    _hasReminder = event?.hasReminder ?? true;
    _reminderMinutesBefore = event?.reminderMinutesBefore ?? 15;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _eventDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _eventDate = DateTimeUtils.dateOnly(picked));
    }
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
    );
    if (picked != null) {
      setState(() {
        _startTime = picked;
        _timeError = null;
      });
    }
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _endTime,
    );
    if (picked != null) {
      setState(() {
        _endTime = picked;
        _timeError = null;
      });
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final startMinutes = DateTimeUtils.toMinutes(_startTime);
    final endMinutes = DateTimeUtils.toMinutes(_endTime);
    if (endMinutes <= startMinutes) {
      setState(() => _timeError = l10n.invalidTimeRange);
      return;
    }

    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final existing = widget.existingEvent;
      final event = EventModel(
        id: existing?.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        eventDate: _eventDate,
        startMinutes: startMinutes,
        endMinutes: endMinutes,
        location: _locationController.text.trim(),
        hasReminder: _hasReminder,
        reminderMinutesBefore: _reminderMinutesBefore,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );
      await context.read<CalendarViewModel>().saveEvent(event);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorGeneric)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.tempoTheme.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                widget.existingEvent == null ? l10n.newEvent : l10n.editEvent,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.eventTitleLabel,
                  hintText: l10n.eventTitleHint,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l10n.requiredField
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: '${l10n.eventDescriptionLabel} (${l10n.optional})',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: '${l10n.locationLabel} (${l10n.optional})',
                  hintText: l10n.locationHint,
                  prefixIcon: const Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(
                  DateTimeUtils.formatFullDate(_eventDate, l10n.localeCode),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickStartTime,
                      icon: const Icon(Icons.schedule_rounded, size: 18),
                      label: Text(
                        '${l10n.startTime}: ${DateTimeUtils.formatMinutes(DateTimeUtils.toMinutes(_startTime), l10n.localeCode)}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickEndTime,
                      icon: const Icon(Icons.schedule_outlined, size: 18),
                      label: Text(
                        '${l10n.endTime}: ${DateTimeUtils.formatMinutes(DateTimeUtils.toMinutes(_endTime), l10n.localeCode)}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              if (_timeError != null) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  _timeError!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 12),
                ),
              ],
              const SizedBox(height: 12),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.setReminder),
                value: _hasReminder,
                onChanged: (val) => setState(() => _hasReminder = val),
              ),
              if (_hasReminder)
                Wrap(
                  spacing: 8,
                  children: <int>[0, 10, 15, 30, 60].map((mins) {
                    return ChoiceChip(
                      label: Text(
                        mins == 0
                            ? l10n.reminderAtTime
                            : l10n.reminderMinutesBefore(mins),
                      ),
                      selected: _reminderMinutesBefore == mins,
                      onSelected: (_) =>
                          setState(() => _reminderMinutesBefore = mins),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 18),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(l10n.save),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
