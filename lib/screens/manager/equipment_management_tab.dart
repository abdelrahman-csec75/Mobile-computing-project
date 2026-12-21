import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/equipment.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/equipment_image.dart';
import 'set_rent_and_quant.dart';

class EquipmentManagementTab extends StatefulWidget {
  const EquipmentManagementTab({super.key});

  @override
  State<EquipmentManagementTab> createState() => _EquipmentManagementTabState();
}

class _EquipmentManagementTabState extends State<EquipmentManagementTab> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CatalogProvider>().startCatalogSync();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openManageScreen([Equipment? item]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ManageEquipmentScreen(equipment: item),
      ),
    );
  }

  Future<void> _confirmDelete(Equipment item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete equipment'),
        content: Text('Are you sure you want to delete "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: Colors.redAccent,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await context.read<CatalogProvider>().deleteEquipment(item.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"${item.name}" deleted')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete equipment: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    if (user?.role != 'owner') {
      return const EmptyState(
        icon: Icons.lock_outline,
        title: 'Access restricted',
        message: 'Only facility owners can manage equipment.',
      );
    }

    final catalog = context.watch<CatalogProvider>();
    final query = _query.trim().toLowerCase();
    final items = catalog.equipment.where((item) {
      if (query.isEmpty) return true;
      return item.name.toLowerCase().contains(query) ||
          catalog.categoryOf(item.categoryId).name.toLowerCase().contains(query);
    }).toList();

    Widget body;
    if (catalog.isLoadingEquipment && catalog.equipment.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (catalog.equipmentError != null && catalog.equipment.isEmpty) {
      body = EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load equipment',
        message: 'Check your Firestore rules or internet connection.',
        actionLabel: 'Retry',
        onAction: () => catalog.startCatalogSync(force: true),
      );
    } else if (items.isEmpty) {
      body = const EmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'No equipment found',
        message: 'Tap "Add item" below to add new equipment.',
      );
    } else {
      body = GridView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 88),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.66,
        ),
        itemBuilder: (_, index) {
          final item = items[index];
          final category = catalog.categoryOf(item.categoryId);
          return Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _openManageScreen(item),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        EquipmentImage(
                          image: item.image,
                          fallbackIcon: category.icon,
                          iconSize: 48,
                          cacheWidth: 600,
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Material(
                            color: Colors.white,
                            shape: const CircleBorder(),
                            child: PopupMenuButton<String>(
                              tooltip: 'Equipment actions',
                              onSelected: (action) {
                                if (action == 'Edit') {
                                  _openManageScreen(item);
                                } else if (action == 'Delete') {
                                  _confirmDelete(item);
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'Edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'Delete',
                                  child: Text('Delete'),
                                ),
                              ],
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(Icons.more_vert, size: 20),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.navy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.availableQty} available',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${money(item.price)} / ${item.rentalDurationLabel}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.court,
                          ),
                        ),
                        Text(
                          'Full: ${money(item.fullPrice)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search equipment',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
          ),
          Expanded(child: body),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openManageScreen(),
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
    );
  }
}
