import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/task_model.dart';
import '../../shared/widgets/priority_badge.dart';
import '../settings/settings_viewmodel.dart';
import 'tasks_viewmodel.dart';

Future<void> showTaskFormSheet(
  BuildContext context, {
  TaskModel? existingTask,
  DateTime? initialDate,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => TaskFormSheet(
      existingTask: existingTask,
      initialDate: initialDate,
    ),
  );
}

class TaskFormSheet extends StatefulWidget {
  const TaskFormSheet({
    super.key,
    this.existingTask,
    this.initialDate,
  });

  final TaskModel? existingTask;
  final DateTime? initialDate;

  @override
  State<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<TaskFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  late DateTime _dueDate;
  TimeOfDay? _dueTime;
  late TaskPriority _priority;
  int? _categoryId;
  late bool _hasReminder;
  late int _reminderMinutesBefore;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final task = widget.existingTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController =
        TextEditingController(text: task?.description ?? '');
    _dueDate = task?.dueDate ??
        DateTimeUtils.dateOnly(widget.initialDate ?? DateTime.now());
    _dueTime = task?.dueTimeMinutes != null
        ? DateTimeUtils.fromMinutes(task!.dueTimeMinutes!)
        : null;
    _priority = task?.priority ?? TaskPriority.medium;
    _categoryId = task?.categoryId;
    _hasReminder = task?.hasReminder ?? false;
    _reminderMinutesBefore = task?.reminderMinutesBefore ?? 0;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _dueDate = DateTimeUtils.dateOnly(picked));
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _dueTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _dueTime = picked);
    }
  }

  Future<void> _createQuickCategory() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    Color selectedColor = AppColors.primary;
    int selectedIcon = AppConstants.categoryIconCodes.first;

    final createdId = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.addCustomCategory),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                controller: controller,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: l10n.categoryNameLabel,
                  hintText: l10n.categoryNameHint,
                ),
              ),
              const SizedBox(height: 14),
              Text(l10n.chooseColor, style: Theme.of(ctx).textTheme.bodySmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.accentPalette.map((c) {
                  final active = c.toARGB32() == selectedColor.toARGB32();
                  return GestureDetector(
                    onTap: () => setDialogState(() => selectedColor = c),
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: c,
                      child: active
                          ? const Icon(Icons.check, size: 16, color: Colors.white)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Text(l10n.chooseIcon, style: Theme.of(ctx).textTheme.bodySmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.categoryIconCodes.map((code) {
                  final active = code == selectedIcon;
                  return InkWell(
                    onTap: () => setDialogState(() => selectedIcon = code),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.primary.withValues(alpha: 0.2)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: active
                              ? AppColors.primary
                              : ctx.tempoTheme.border,
                        ),
                      ),
                      child: Icon(AppConstants.iconFromCode(code), size: 20),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                if (controller.text.trim().isEmpty) return;
                final settings = context.read<SettingsViewModel>();
                final cat = await settings.addCategory(
                  name: controller.text.trim(),
                  colorValue: selectedColor.toARGB32(),
                  iconCode: selectedIcon,
                );
                if (ctx.mounted) Navigator.of(ctx).pop(cat.id);
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );

    if (createdId != null && mounted) {
      setState(() => _categoryId = createdId);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    try {
      final now = DateTime.now();
      final existing = widget.existingTask;
      final task = TaskModel(
        id: existing?.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        dueDate: _dueDate,
        dueTimeMinutes:
            _dueTime != null ? DateTimeUtils.toMinutes(_dueTime!) : null,
        priority: _priority,
        categoryId: _categoryId,
        isCompleted: existing?.isCompleted ?? false,
        completedAt: existing?.completedAt,
        hasReminder: _hasReminder,
        reminderMinutesBefore: _reminderMinutesBefore,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );

      await context.read<TasksViewModel>().saveTask(task);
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
    final settings = context.watch<SettingsViewModel>();
    final categories = settings.categories;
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
                widget.existingTask == null ? l10n.newTask : l10n.editTask,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.taskTitleLabel,
                  hintText: l10n.taskTitleHint,
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? l10n.requiredField
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: '${l10n.taskDescriptionLabel} (${l10n.optional})',
                  hintText: l10n.taskDescriptionHint,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined, size: 18),
                      label: Text(
                        DateTimeUtils.formatMediumDate(
                          _dueDate,
                          l10n.localeCode,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(Icons.access_time_rounded, size: 18),
                      label: Text(
                        _dueTime != null
                            ? DateTimeUtils.formatMinutes(
                                DateTimeUtils.toMinutes(_dueTime!),
                                l10n.localeCode,
                              )
                            : '${l10n.dueTime} (${l10n.optional})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  if (_dueTime != null) ...<Widget>[
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: () => setState(() => _dueTime = null),
                      icon: const Icon(Icons.close, size: 18),
                      tooltip: l10n.clear,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              Text(l10n.priority, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: TaskPriority.values.map((p) {
                  final selected = p == _priority;
                  final color = PriorityBadge.colorFor(p);
                  return ChoiceChip(
                    label: Text(PriorityBadge.labelFor(p, l10n)),
                    selected: selected,
                    selectedColor: color.withValues(alpha: 0.22),
                    side: BorderSide(
                      color: selected ? color : context.tempoTheme.border,
                    ),
                    onSelected: (_) => setState(() => _priority = p),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(l10n.category,
                      style: Theme.of(context).textTheme.bodySmall),
                  TextButton.icon(
                    onPressed: _createQuickCategory,
                    icon: const Icon(Icons.add, size: 16),
                    label: Text(l10n.addCustomCategory),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  ChoiceChip(
                    label: Text(l10n.noCategory),
                    selected: _categoryId == null,
                    onSelected: (_) => setState(() => _categoryId = null),
                  ),
                  ...categories.map((cat) {
                    final selected = _categoryId == cat.id;
                    final catColor = Color(cat.colorValue);
                    return ChoiceChip(
                      avatar: Icon(
                        AppConstants.iconFromCode(cat.iconCode),
                        size: 16,
                        color: catColor,
                      ),
                      label: Text(cat.displayName(l10n.localeCode)),
                      selected: selected,
                      selectedColor: catColor.withValues(alpha: 0.2),
                      side: BorderSide(
                        color: selected ? catColor : context.tempoTheme.border,
                      ),
                      onSelected: (_) => setState(() => _categoryId = cat.id),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 12),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.setReminder),
                value: _hasReminder,
                onChanged: (val) => setState(() => _hasReminder = val),
              ),
              if (_hasReminder) ...<Widget>[
                Wrap(
                  spacing: 8,
                  children: <int>[0, 10, 30, 60].map((mins) {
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
                const SizedBox(height: 8),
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
