// Wrapping category chips with selection and category management actions.
// ignore_for_file: curly_braces_in_flow_control_structures

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/category.dart';
import '../../../core/providers/database_providers.dart';
import '../../../core/widgets/lockin_components.dart';
import '../application/categories_providers.dart';
import 'category_editor_sheet.dart';

/// Selects a category or opens category management.
class CategoryPicker extends ConsumerWidget {
  /// Creates a category picker.
  const CategoryPicker({
    super.key,
    required this.selectedId,
    required this.onSelected,
  });

  /// Currently selected category ID.
  final String? selectedId;

  /// Called when a category selection changes.
  final ValueChanged<String?> onSelected;

  Future<void> _edit(BuildContext context, Category category) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => CategoryEditorSheet(category: category),
      );
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(categoriesProvider)
      .when(
        loading: () => const LinearProgressIndicator(),
        error: (_, _) => TextButton.icon(
          onPressed: () => ref.invalidate(categoriesProvider),
          icon: const Icon(Icons.refresh),
          label: const Text('Categories are unavailable. Retry'),
        ),
        data: (categories) => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            lockinChoiceChip(
              context: context,
              label: 'No category',
              selected: selectedId == null,
              onTap: () => onSelected(null),
            ),
            for (final category in categories)
              GestureDetector(
                onLongPress: () => showModalBottomSheet<void>(
                  context: context,
                  builder: (sheetContext) => SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          title: const Text('Edit'),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            _edit(context, category);
                          },
                        ),
                        ListTile(
                          title: const Text('Delete'),
                          onTap: () async {
                            Navigator.pop(sheetContext);
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (dialog) => AlertDialog(
                                title: Text('Delete ${category.name}?'),
                                content: const Text(
                                  'Tasks in this category will become uncategorized.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(dialog, false),
                                    child: const Text('Cancel'),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.pop(dialog, true),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true) {
                              try {
                                await ref
                                    .read(categoryRepositoryProvider)
                                    .delete(category.id);
                              } on Exception {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Could not delete this category.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                child: lockinChoiceChip(
                  context: context,
                  avatar: CircleAvatar(
                    backgroundColor: Color(category.colorValue),
                    radius: 6,
                  ),
                  label: category.name,
                  selected: selectedId == category.id,
                  onTap: () => onSelected(category.id),
                ),
              ),
            ActionChip(
              label: const Text('+ New'),
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => const CategoryEditorSheet(),
              ),
            ),
          ],
        ),
      );
}
