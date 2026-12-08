import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/category_model.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/tempo_card.dart';
import '../tasks/tasks_viewmodel.dart';
import 'settings_viewmodel.dart';

class CategoriesManagementScreen extends StatelessWidget {
  const CategoriesManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsViewModel>();
    final categories = settings.categories;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.categoriesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'categories_fab',
        onPressed: () => _showCategoryDialog(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.newCategory),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final category = categories[index];
          final color = Color(category.colorValue);
          return TempoCard(
            onTap: () => _showCategoryDialog(context, existing: category),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    AppConstants.iconFromCode(category.iconCode),
                    color: color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    category.displayName(l10n.localeCode),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (!category.isDefault)
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () async {
                      final confirmed = await showConfirmDialog(
                        context,
                        title: l10n.deleteCategoryTitle,
                        message: l10n.deleteCategoryMessage,
                        confirmLabel: l10n.delete,
                      );
                      if (confirmed && category.id != null && context.mounted) {
                        await settings.deleteCategory(category.id!);
                        if (context.mounted) {
                          await context.read<TasksViewModel>().loadTasks();
                        }
                      }
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showCategoryDialog(
    BuildContext context, {
    CategoryModel? existing,
  }) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(
      text: existing?.displayName(l10n.localeCode) ?? '',
    );
    Color selectedColor = existing != null
        ? Color(existing.colorValue)
        : AppColors.primary;
    int selectedIcon =
        existing?.iconCode ?? AppConstants.categoryIconCodes.first;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? l10n.newCategory : l10n.editCategory),
          content: SingleChildScrollView(
            child: Column(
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
                Text(
                  l10n.chooseColor,
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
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
                const SizedBox(height: 14),
                Text(
                  l10n.chooseIcon,
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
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
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                final text = controller.text.trim();
                if (text.isEmpty) return;
                final settings = context.read<SettingsViewModel>();
                if (existing == null) {
                  await settings.addCategory(
                    name: text,
                    colorValue: selectedColor.toARGB32(),
                    iconCode: selectedIcon,
                  );
                } else {
                  await settings.updateCategory(
                    existing.copyWith(
                      name: l10n.isArabic ? existing.name : text,
                      nameAr: l10n.isArabic ? text : existing.nameAr,
                      colorValue: selectedColor.toARGB32(),
                      iconCode: selectedIcon,
                    ),
                  );
                }
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
