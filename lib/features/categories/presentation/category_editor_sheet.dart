// Bottom sheet for creating, editing, and deleting categories.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/domain/category.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/providers/database_providers.dart';
import '../../../core/theme/app_colors.dart';

/// Creates or edits one reusable category.
class CategoryEditorSheet extends ConsumerStatefulWidget {
  /// Opens category creation or editing.
  const CategoryEditorSheet({super.key, this.category});

  /// Existing category, or null for creation.
  final Category? category;
  @override
  ConsumerState<CategoryEditorSheet> createState() =>
      _CategoryEditorSheetState();
}

class _CategoryEditorSheetState extends ConsumerState<CategoryEditorSheet> {
  late final TextEditingController _name;
  late int _color;
  String? _error;
  bool _saving = false;
  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.category?.name);
    _color =
        widget.category?.colorValue ??
        AppColors.categoryPalette.first.toARGB32();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty || name.length > 50) {
      setState(() => _error = 'Enter a name from 1 to 50 characters.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repository = ref.read(categoryRepositoryProvider);
      final old = widget.category;
      final value = Category(
        id: old?.id ?? '',
        name: name,
        colorValue: _color,
        sortOrder: old?.sortOrder ?? 0,
        iconKey: old?.iconKey,
        createdAt: old?.createdAt ?? ref.read(clockProvider).now().toUtc(),
      );
      if (old == null) {
        await repository.create(value);
      } else {
        await repository.update(value);
      }
      if (mounted) Navigator.pop(context);
    } on Exception catch (error) {
      setState(
        () => _error = error.toString().contains('UNIQUE')
            ? 'A category with this name already exists.'
            : 'Could not save this category.',
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppConstants.spacing24,
        AppConstants.spacing24,
        AppConstants.spacing24,
        MediaQuery.viewInsetsOf(context).bottom + AppConstants.spacing24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.category == null ? 'New category' : 'Edit category',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            autofocus: true,
            maxLength: 50,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            children: [
              for (final color in AppColors.categoryPalette)
                Semantics(
                  button: true,
                  label: 'Choose category color',
                  child: InkWell(
                    onTap: () => setState(() => _color = color.toARGB32()),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: color,
                      child: _color == color.toARGB32()
                          ? const Icon(
                              Icons.check,
                              size: 18,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                ),
            ],
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Saving…' : 'Save'),
          ),
        ],
      ),
    ),
  );
}
