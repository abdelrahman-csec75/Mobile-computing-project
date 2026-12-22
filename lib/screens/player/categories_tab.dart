import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/catalog_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/empty_state.dart';
import 'product_list_screen.dart';

class CategoriesTab extends StatefulWidget {
  const CategoriesTab({super.key});

  @override
  State<CategoriesTab> createState() => _CategoriesTabState();
}

class _CategoriesTabState extends State<CategoriesTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CatalogProvider>().startCategoriesSync();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final isOwner = context.watch<UserProvider>().user?.role == 'owner';

    if (catalog.isLoadingCategories && catalog.categories.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (catalog.categoriesError != null && catalog.categories.isEmpty) {
      return EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load categories',
        message: 'Check your Firestore rules or internet connection.',
        actionLabel: 'Retry',
        onAction: () => catalog.startCategoriesSync(force: true),
      );
    }

    if (catalog.categories.isEmpty) {
      return const EmptyState(
        icon: Icons.grid_view_outlined,
        title: 'No categories yet',
        message: 'Categories added by the facility owner will appear here.',
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: catalog.categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 1,
      ),
      itemBuilder: (_, i) {
        final c = catalog.categories[i];
        return CategoryTile(
          category: c,
          itemCount: catalog.byCategory(c.id).length,
          onTap: isOwner
              ? () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Category details are view-only for owners'),
                  ),
                )
              : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductListScreen(category: c),
                  ),
                ),
        );
      },
    );
  }
}
