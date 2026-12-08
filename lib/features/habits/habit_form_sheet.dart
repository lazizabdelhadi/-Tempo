import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/habit_model.dart';
import 'habits_viewmodel.dart';

Future<void> showHabitFormSheet(
  BuildContext context, {
  HabitModel? existingHabit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => HabitFormSheet(existingHabit: existingHabit),
  );
}

class HabitFormSheet extends StatefulWidget {
  const HabitFormSheet({super.key, this.existingHabit});

  final HabitModel? existingHabit;

  @override
  State<HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<HabitFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late int _iconCode;
  late Color _color;
  late Set<int> _weekdays;
  late bool _hasReminder;
  late TimeOfDay _reminderTime;
  bool _showDayError = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final habit = widget.existingHabit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _iconCode = habit?.iconCode ?? AppConstants.habitIconCodes.first;
    _color = habit != null ? Color(habit.colorValue) : AppColors.primary;
    _weekdays = habit != null
        ? Set<int>.from(habit.weekdays)
        : <int>{1, 2, 3, 4, 5, 6, 7};
    _hasReminder = habit?.hasReminder ?? false;
    _reminderTime = habit?.reminderMinutes != null
        ? DateTimeUtils.fromMinutes(habit!.reminderMinutes!)
        : const TimeOfDay(hour: 20, minute: 0);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) {
      setState(() => _reminderTime = picked);
    }
  }

  Future<void> _save() async {
    final validForm = _formKey.currentState?.validate() ?? false;
    if (_weekdays.isEmpty) {
      setState(() => _showDayError = true);
      return;
    }
    if (!validForm) return;

    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final existing = widget.existingHabit;
      final habit = HabitModel(
        id: existing?.id,
        name: _nameController.text.trim(),
        iconCode: _iconCode,
        colorValue: _color.toARGB32(),
        weekdays: Set<int>.from(_weekdays),
        reminderMinutes:
            _hasReminder ? DateTimeUtils.toMinutes(_reminderTime) : null,
        hasReminder: _hasReminder,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );
      await context.read<HabitsViewModel>().saveHabit(habit);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.tempoTheme;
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
                    color: ext.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                widget.existingHabit == null ? l10n.newHabit : l10n.editHabit,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: l10n.habitNameLabel,
                  hintText: l10n.habitNameHint,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l10n.requiredField
                    : null,
              ),
              if (widget.existingHabit == null) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  l10n.habitSuggestionsLabel,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: List<Widget>.generate(
                    l10n.habitSuggestions.length,
                    (i) => ActionChip(
                      label: Text(l10n.habitSuggestions[i]),
                      onPressed: () {
                        setState(() {
                          _nameController.text = l10n.habitSuggestions[i];
                          if (i < AppConstants.habitIconCodes.length) {
                            _iconCode = AppConstants.habitIconCodes[i];
                          }
                        });
                      },
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(l10n.chooseIcon, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.habitIconCodes.map((code) {
                  final active = code == _iconCode;
                  return InkWell(
                    onTap: () => setState(() => _iconCode = code),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: active
                            ? _color.withValues(alpha: 0.2)
                            : ext.surfaceElevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: active ? _color : ext.border,
                        ),
                      ),
                      child: Icon(
                        AppConstants.iconFromCode(code),
                        size: 20,
                        color: active ? _color : ext.textSecondary,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text(l10n.chooseColor, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: AppConstants.accentPalette.map((c) {
                  final active = c.toARGB32() == _color.toARGB32();
                  return GestureDetector(
                    onTap: () => setState(() => _color = c),
                    child: CircleAvatar(
                      radius: 15,
                      backgroundColor: c,
                      child: active
                          ? const Icon(
                              Icons.check,
                              size: 16,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(l10n.repeatDays,
                      style: Theme.of(context).textTheme.bodySmall),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _weekdays = <int>{1, 2, 3, 4, 5, 6, 7};
                        _showDayError = false;
                      });
                    },
                    child: Text(l10n.everyDay),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List<Widget>.generate(7, (index) {
                  final weekday = index + 1;
                  final selected = _weekdays.contains(weekday);
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          setState(() {
                            if (selected) {
                              _weekdays.remove(weekday);
                            } else {
                              _weekdays.add(weekday);
                              _showDayError = false;
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? _color.withValues(alpha: 0.22)
                                : ext.surfaceElevated,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected ? _color : ext.border,
                            ),
                          ),
                          child: Text(
                            l10n.weekdayShort(weekday),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected
                                  ? Theme.of(context).colorScheme.onSurface
                                  : ext.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              if (_showDayError) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  l10n.selectAtLeastOneDay,
                  style: const TextStyle(color: AppColors.danger, fontSize: 12),
                ),
              ],
              const SizedBox(height: 12),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.habitReminder),
                value: _hasReminder,
                onChanged: (v) => setState(() => _hasReminder = v),
              ),
              if (_hasReminder) ...<Widget>[
                OutlinedButton.icon(
                  onPressed: _pickReminderTime,
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text(
                    DateTimeUtils.formatMinutes(
                      DateTimeUtils.toMinutes(_reminderTime),
                      l10n.localeCode,
                    ),
                  ),
                ),
              ],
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
