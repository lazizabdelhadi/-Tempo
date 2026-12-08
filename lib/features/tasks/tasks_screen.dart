import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/category_model.dart';
import '../../data/models/task_model.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/priority_badge.dart';
import '../../shared/widgets/tempo_card.dart';
import '../settings/settings_viewmodel.dart';
import 'task_form_sheet.dart';
import 'tasks_viewmodel.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tasksVm = context.watch<TasksViewModel>();
    final settingsVm = context.watch<SettingsViewModel>();
    final tasks = tasksVm.filteredTasks();

    if (_searchController.text != tasksVm.searchQuery) {
      _searchController.text = tasksVm.searchQuery;
      _searchController.selection = TextSelection.fromPosition(
        TextPosition(offset: _searchController.text.length),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tasksTitle),
        actions: <Widget>[
          if (tasksVm.categoryFilterId != null ||
              tasksVm.priorityFilter != null ||
              tasksVm.searchQuery.isNotEmpty)
            TextButton(
              onPressed: () {
                _searchController.clear();
                tasksVm.clearFilters();
              },
              child: Text(l10n.clear),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'tasks_fab',
        onPressed: () => showTaskFormSheet(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.newTask),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: tasksVm.setSearchQuery,
              decoration: InputDecoration(
                hintText: l10n.searchTasksHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: tasksVm.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          tasksVm.setSearchQuery('');
                        },
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: <Widget>[
                _FilterTabChip(
                  label: l10n.filterAll,
                  selected: tasksVm.filterTab == TaskFilterTab.all,
                  onTap: () => tasksVm.setFilterTab(TaskFilterTab.all),
                ),
                const SizedBox(width: 8),
                _FilterTabChip(
                  label: l10n.filterToday,
                  selected: tasksVm.filterTab == TaskFilterTab.today,
                  onTap: () => tasksVm.setFilterTab(TaskFilterTab.today),
                ),
                const SizedBox(width: 8),
                _FilterTabChip(
                  label: l10n.filterUpcoming,
                  selected: tasksVm.filterTab == TaskFilterTab.upcoming,
                  onTap: () => tasksVm.setFilterTab(TaskFilterTab.upcoming),
                ),
                const SizedBox(width: 8),
                _FilterTabChip(
                  label: l10n.filterCompleted,
                  selected: tasksVm.filterTab == TaskFilterTab.completed,
                  onTap: () => tasksVm.setFilterTab(TaskFilterTab.completed),
                ),
                const SizedBox(width: 8),
                _FilterTabChip(
                  label: l10n.filterOverdue,
                  selected: tasksVm.filterTab == TaskFilterTab.overdue,
                  onTap: () => tasksVm.setFilterTab(TaskFilterTab.overdue),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: <Widget>[
                _CompactDropdownChip<int?>(
                  label: tasksVm.categoryFilterId == null
                      ? l10n.allCategories
                      : (settingsVm
                              .categoryById(tasksVm.categoryFilterId)
                              ?.displayName(l10n.localeCode) ??
                          l10n.allCategories),
                  isActive: tasksVm.categoryFilterId != null,
                  onTap: () => _pickCategoryFilter(
                    context,
                    settingsVm.categories,
                    tasksVm,
                    l10n,
                  ),
                ),
                const SizedBox(width: 8),
                _CompactDropdownChip<TaskPriority?>(
                  label: tasksVm.priorityFilter == null
                      ? l10n.allPriorities
                      : PriorityBadge.labelFor(tasksVm.priorityFilter!, l10n),
                  isActive: tasksVm.priorityFilter != null,
                  onTap: () => _pickPriorityFilter(context, tasksVm, l10n),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: tasksVm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : tasksVm.errorMessage != null
                    ? EmptyStateView(
                        icon: Icons.error_outline_rounded,
                        title: l10n.errorGeneric,
                        subtitle: tasksVm.errorMessage!,
                        actionLabel: l10n.retry,
                        onAction: tasksVm.loadTasks,
                      )
                    : tasks.isEmpty
                        ? EmptyStateView(
                            icon: Icons.task_alt_rounded,
                            title: l10n.emptyTasksTitle,
                            subtitle: l10n.emptyTasksSubtitle,
                            actionLabel: l10n.newTask,
                            onAction: () => showTaskFormSheet(context),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                            itemCount: tasks.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final task = tasks[index];
                              final category =
                                  settingsVm.categoryById(task.categoryId);
                              return TaskTile(
                                task: task,
                                category: category,
                                onToggle: () =>
                                    tasksVm.toggleTaskCompletion(task),
                                onEdit: () => showTaskFormSheet(
                                  context,
                                  existingTask: task,
                                ),
                                onDelete: () async {
                                  final confirmed = await showConfirmDialog(
                                    context,
                                    title: l10n.deleteTaskTitle,
                                    message: l10n.deleteTaskMessage,
                                    confirmLabel: l10n.delete,
                                  );
                                  if (confirmed && task.id != null) {
                                    await tasksVm.deleteTask(task.id!);
                                  }
                                },
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickCategoryFilter(
    BuildContext context,
    List<CategoryModel> categories,
    TasksViewModel vm,
    AppLocalizations l10n,
  ) async {
    final result = await showModalBottomSheet<int?>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: <Widget>[
            ListTile(
              title: Text(l10n.allCategories),
              trailing: vm.categoryFilterId == null
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.of(ctx).pop(-1),
            ),
            ...categories.map(
              (c) => ListTile(
                leading: Icon(
                  AppConstants.iconFromCode(c.iconCode),
                  color: Color(c.colorValue),
                ),
                title: Text(c.displayName(l10n.localeCode)),
                trailing: vm.categoryFilterId == c.id
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () => Navigator.of(ctx).pop(c.id),
              ),
            ),
          ],
        ),
      ),
    );
    if (result == -1) {
      vm.setCategoryFilter(null);
    } else if (result != null) {
      vm.setCategoryFilter(result);
    }
  }

  Future<void> _pickPriorityFilter(
    BuildContext context,
    TasksViewModel vm,
    AppLocalizations l10n,
  ) async {
    final result = await showModalBottomSheet<int?>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: <Widget>[
            ListTile(
              title: Text(l10n.allPriorities),
              trailing: vm.priorityFilter == null
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.of(ctx).pop(-1),
            ),
            ...TaskPriority.values.map(
              (p) => ListTile(
                leading: Icon(
                  Icons.flag_rounded,
                  color: PriorityBadge.colorFor(p),
                ),
                title: Text(PriorityBadge.labelFor(p, l10n)),
                trailing: vm.priorityFilter == p
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () => Navigator.of(ctx).pop(p.value),
              ),
            ),
          ],
        ),
      ),
    );
    if (result == -1) {
      vm.setPriorityFilter(null);
    } else if (result != null) {
      vm.setPriorityFilter(TaskPriority.fromValue(result));
    }
  }
}

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.category,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final TaskModel task;
  final CategoryModel? category;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.tempoTheme;
    final overdue = task.isOverdue(DateTime.now());

    return TempoCard(
      onTap: onEdit,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderColor: overdue ? AppColors.danger.withValues(alpha: 0.45) : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Checkbox(
            value: task.isCompleted,
            onChanged: (_) => onToggle(),
            activeColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        task.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontSize: 15,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: task.isCompleted ? ext.textMuted : null,
                            ),
                      ),
                    ),
                    IconButton(
                      onPressed: onDelete,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: ext.textMuted,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      tooltip: l10n.delete,
                    ),
                  ],
                ),
                if (task.description.trim().isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    task.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: ext.textSecondary,
                        ),
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    PriorityBadge(priority: task.priority),
                    if (category != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Color(category!.colorValue)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          category!.displayName(l10n.localeCode),
                          style: TextStyle(
                            color: Color(category!.colorValue),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.event_outlined,
                          size: 13,
                          color: overdue ? AppColors.danger : ext.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          DateTimeUtils.formatShortDate(
                            task.dueDate,
                            l10n.localeCode,
                          ),
                          style: TextStyle(
                            fontSize: 11,
                            color: overdue ? AppColors.danger : ext.textSecondary,
                            fontWeight:
                                overdue ? FontWeight.w600 : FontWeight.w500,
                          ),
                        ),
                        if (task.dueTimeMinutes != null) ...<Widget>[
                          const SizedBox(width: 4),
                          Text(
                            DateTimeUtils.formatMinutes(
                              task.dueTimeMinutes!,
                              l10n.localeCode,
                            ),
                            style: TextStyle(
                              fontSize: 11,
                              color:
                                  overdue ? AppColors.danger : ext.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (overdue)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.danger.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          l10n.overdueBadge,
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.danger,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    if (task.hasReminder && !task.isCompleted)
                      Icon(
                        Icons.notifications_active_outlined,
                        size: 14,
                        color: AppColors.primaryLight,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterTabChip extends StatelessWidget {
  const _FilterTabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _CompactDropdownChip<T> extends StatelessWidget {
  const _CompactDropdownChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.tempoTheme;
    return ActionChip(
      onPressed: onTap,
      backgroundColor: isActive
          ? AppColors.primary.withValues(alpha: 0.18)
          : ext.surfaceElevated,
      side: BorderSide(color: isActive ? AppColors.primary : ext.border),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(label, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
        ],
      ),
    );
  }
}
