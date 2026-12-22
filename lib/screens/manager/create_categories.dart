import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/category.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/empty_state.dart';

class CreateCategoriesScreen extends StatefulWidget {
  const CreateCategoriesScreen({super.key});

  @override
  State<CreateCategoriesScreen> createState() => _CreateCategoriesScreenState();
}

class _CreateCategoriesScreenState extends State<CreateCategoriesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  IconData _selectedIcon = Category.iconOptions.values.first;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CatalogProvider>().startCategoriesSync();
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _createCategory() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final created = await context.read<CatalogProvider>().createCategory(
        name: _nameCtrl.text,
        icon: _selectedIcon,
      );
      if (!mounted) return;
      _nameCtrl.clear();
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Category "${created.name}" created (${created.id})'),
        ),
      );
    } on StateError catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } on ArgumentError catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message.toString())));
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Could not save category.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save category: $e')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    if (user?.role != 'owner') {
      return const Scaffold(
        appBar: AppNavBar(title: 'Create Category', showBack: true),
        body: EmptyState(
          icon: Icons.lock_outline,
          title: 'Access restricted',
          message: 'Only facility owners can create categories.',
        ),
      );
    }

    final catalog = context.watch<CatalogProvider>();
    final previewName = _nameCtrl.text.trim().isEmpty
        ? 'New Category'
        : _nameCtrl.text.trim();
    final previewCategory = Category(
      id: 'preview',
      name: previewName,
      icon: _selectedIcon,
    );

    return Scaffold(
      appBar: const AppNavBar(title: 'Create Category', showBack: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Preview',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.navy,
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: SizedBox(
                  width: 164,
                  height: 164,
                  child: CategoryTile(
                    category: previewCategory,
                    itemCount: 0,
                    onTap: () {},
                  ),
                ),
              ),
              const SizedBox(height: 24),
              CustomTextField(
                controller: _nameCtrl,
                label: 'Category name',
                icon: Icons.category_outlined,
                textInputAction: TextInputAction.done,
                validator: (v) {
                  final trimmed = v?.trim() ?? '';
                  if (trimmed.isEmpty) return 'Enter a category name';
                  if (trimmed.length < 2) {
                    return 'Name must be at least 2 characters';
                  }
                  if (trimmed.length > 40) {
                    return 'Name must be 40 characters or less';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'Choose an icon',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.navy,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final entry in Category.iconOptions.entries)
                    _IconOptionButton(
                      icon: entry.value,
                      selected:
                          entry.value.codePoint == _selectedIcon.codePoint,
                      onTap: () => setState(() => _selectedIcon = entry.value),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: _isSaving ? null : _createCategory,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Create category'),
              ),
              const SizedBox(height: 28),
              Text(
                'Current categories (${catalog.categories.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.navy,
                ),
              ),
              const SizedBox(height: 10),
              if (catalog.isLoadingCategories && catalog.categories.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (catalog.categories.isEmpty)
                const Text(
                  'No categories in Firestore yet.',
                  style: TextStyle(color: AppTheme.muted),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in catalog.categories)
                      Chip(
                        avatar: Icon(c.icon, size: 18, color: AppTheme.court),
                        label: Text(
                          c.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.navy,
                          ),
                        ),
                        backgroundColor: Colors.white,
                        side: BorderSide.none,
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconOptionButton extends StatelessWidget {
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _IconOptionButton({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppTheme.court : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppTheme.courtDark : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Icon(
            icon,
            color: selected ? AppTheme.ball : AppTheme.court,
          ),
        ),
      ),
    );
  }
}
