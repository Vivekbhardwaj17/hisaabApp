import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/category_model.dart';
import '../../providers/category_provider.dart';
import '../../widgets/icon_color_picker.dart';

class CategoriesSettingsScreen extends StatelessWidget {
  const CategoriesSettingsScreen({super.key});

  Future<void> _openEditor(BuildContext context, {CategoryModel? existing}) async {
    final nameController = TextEditingController(text: existing?.name ?? '');
    int selectedIcon = existing?.icon ?? Icons.category_outlined.codePoint;
    int selectedColor = existing?.color ?? 0xFF3D5AFE;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: 20 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      existing == null ? 'Add Category' : 'Edit Category',
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Category Name'),
                    ),
                    const SizedBox(height: 20),
                    IconColorPicker(
                      selectedIcon: selectedIcon,
                      selectedColor: selectedColor,
                      onIconSelected: (v) => setSheetState(() => selectedIcon = v),
                      onColorSelected: (v) => setSheetState(() => selectedColor = v),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () async {
                        final name = nameController.text.trim();
                        if (name.isEmpty) return;
                        final provider = ctx.read<CategoryProvider>();
                        if (existing == null) {
                          await provider.addCategory(
                            CategoryModel(name: name, icon: selectedIcon, color: selectedColor),
                          );
                        } else {
                          await provider.updateCategory(
                            existing.copyWith(name: name, icon: selectedIcon, color: selectedColor),
                          );
                        }
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                      child: const Text('Save'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, CategoryModel category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Delete "${category.name}"? Existing expenses will keep this category name.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true && category.id != null && context.mounted) {
      await context.read<CategoryProvider>().deleteCategory(category.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoryProvider>().categories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () => _openEditor(context)),
        ],
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final c = categories[i];
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: c.colorValue.withValues(alpha: 0.15),
                  child: Icon(c.iconData, color: c.colorValue),
                ),
                title: Text(c.name),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit_outlined, size: 20), onPressed: () => _openEditor(context, existing: c)),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20),
                      onPressed: () => _confirmDelete(context, c),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
