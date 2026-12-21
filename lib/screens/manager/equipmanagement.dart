import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/equipment.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/equipment_image.dart';

class ManageEquipmentScreen extends StatefulWidget {
  final Equipment? equipment;

  const ManageEquipmentScreen({super.key, this.equipment});

  @override
  State<ManageEquipmentScreen> createState() => _ManageEquipmentScreenState();
}

class _ManageEquipmentScreenState extends State<ManageEquipmentScreen> {
  static const int _maxImageBytes = 550 * 1024;

  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _rentalPriceCtrl;
  late final TextEditingController _fullPriceCtrl;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _descCtrl;

  String? _selectedCategoryId;
  String _imageValue = '';
  bool _isSaving = false;

  bool get _isEditing => widget.equipment != null;

  @override
  void initState() {
    super.initState();
    final item = widget.equipment;
    _nameCtrl = TextEditingController(text: item?.name ?? '');
    _rentalPriceCtrl = TextEditingController(
      text: item != null ? _formatNumber(item.price) : '',
    );
    _fullPriceCtrl = TextEditingController(
      text: item != null ? _formatNumber(item.fullPrice) : '',
    );
    _qtyCtrl = TextEditingController(
      text: item != null ? '${item.availableQty}' : '1',
    );
    _descCtrl = TextEditingController(text: item?.description ?? '');
    _selectedCategoryId = item?.categoryId;
    _imageValue = item?.image ?? '';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CatalogProvider>().startCatalogSync();
      }
    });
  }

  String _formatNumber(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _rentalPriceCtrl.dispose();
    _fullPriceCtrl.dispose();
    _qtyCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 65,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      if (bytes.length > _maxImageBytes) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Image is too large. Please choose a smaller image.'),
          ),
        );
        return;
      }

      final ext = file.name.toLowerCase().endsWith('.png') ? 'png' : 'jpeg';
      final dataUri = 'data:image/$ext;base64,${base64Encode(bytes)}';
      if (!mounted) return;
      setState(() => _imageValue = dataUri);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to pick image: $e')),
      );
    }
  }

  Future<void> _enterImageUrl() async {
    final ctrl = TextEditingController(
      text: _imageValue.startsWith('http') ? _imageValue : '',
    );
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Image URL'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'https://...',
            hintText: 'Paste an image URL',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Use URL'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (result != null && result.isNotEmpty && mounted) {
      setState(() => _imageValue = result);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final catalog = context.read<CatalogProvider>();
    final categoryId =
        _selectedCategoryId ??
        (catalog.categories.isNotEmpty ? catalog.categories.first.id : null);
    if (categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please create a category first.')),
      );
      return;
    }

    if (!_isEditing && _imageValue.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload an image for the equipment.'),
        ),
      );
      return;
    }

    final rentalPrice = double.parse(_rentalPriceCtrl.text.trim());
    final fullPrice = double.parse(_fullPriceCtrl.text.trim());
    final qty = int.parse(_qtyCtrl.text.trim());

    setState(() => _isSaving = true);
    try {
      if (_isEditing) {
        await catalog.updateEquipment(
          id: widget.equipment!.id,
          name: _nameCtrl.text,
          categoryId: categoryId,
          rentalPrice: rentalPrice,
          fullPrice: fullPrice,
          availableQty: qty,
          description: _descCtrl.text,
          image: _imageValue,
        );
      } else {
        await catalog.createEquipment(
          name: _nameCtrl.text,
          categoryId: categoryId,
          rentalPrice: rentalPrice,
          fullPrice: fullPrice,
          availableQty: qty,
          description: _descCtrl.text,
          image: _imageValue,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Equipment updated successfully'
                : 'Equipment added successfully',
          ),
        ),
      );
      Navigator.pop(context);
    } on ArgumentError catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message.toString())),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Could not save equipment.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save equipment: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _delete() async {
    final item = widget.equipment;
    if (item == null) return;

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

    setState(() => _isSaving = true);
    try {
      await context.read<CatalogProvider>().deleteEquipment(item.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"${item.name}" deleted')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete equipment: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _validatePositivePrice(String? value, String label) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter $label';
    final parsed = double.tryParse(trimmed);
    if (parsed == null || parsed <= 0) return 'Enter a valid amount > 0';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    if (user?.role != 'owner') {
      return Scaffold(
        appBar: AppNavBar(
          title: _isEditing ? 'Edit Equipment' : 'Add Equipment',
          showBack: true,
        ),
        body: const EmptyState(
          icon: Icons.lock_outline,
          title: 'Access restricted',
          message: 'Only facility owners can manage equipment.',
        ),
      );
    }

    final catalog = context.watch<CatalogProvider>();
    final categories = catalog.categories;
    final activeCategoryId =
        categories.any((c) => c.id == _selectedCategoryId)
        ? _selectedCategoryId
        : (categories.isNotEmpty ? categories.first.id : null);
    final previewIcon = activeCategoryId != null
        ? catalog.categoryOf(activeCategoryId).icon
        : Icons.sports_tennis;

    return Scaffold(
      appBar: AppNavBar(
        title: _isEditing ? 'Edit Equipment' : 'Add Equipment',
        showBack: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Equipment image',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.navy,
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox(
                    width: 180,
                    height: 180,
                    child: EquipmentImage(
                      image: _imageValue,
                      fallbackIcon: previewIcon,
                      iconSize: 64,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isSaving
                          ? null
                          : () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Gallery'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isSaving
                          ? null
                          : () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Camera'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.outlined(
                    tooltip: 'Paste image URL',
                    onPressed: _isSaving ? null : _enterImageUrl,
                    icon: const Icon(Icons.link),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              CustomTextField(
                controller: _nameCtrl,
                label: 'Equipment name',
                icon: Icons.sports_tennis,
                textInputAction: TextInputAction.next,
                validator: (v) {
                  final trimmed = v?.trim() ?? '';
                  if (trimmed.isEmpty) return 'Enter equipment name';
                  if (trimmed.length < 2) {
                    return 'Name must be at least 2 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: activeCategoryId,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: [
                  for (final c in categories)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                onChanged: _isSaving
                    ? null
                    : (value) => setState(() => _selectedCategoryId = value),
                validator: (v) => v == null ? 'Select a category' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _rentalPriceCtrl,
                label: 'Rental cost (EGP · static 1 week)',
                icon: Icons.payments_outlined,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                validator: (v) => _validatePositivePrice(v, 'rental cost'),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.soft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.schedule, color: AppTheme.court),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rental duration',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.muted,
                            ),
                          ),
                          Text(
                            '1 week (static)',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.lock_outline, size: 18, color: AppTheme.muted),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _fullPriceCtrl,
                label: 'Full price (EGP)',
                icon: Icons.sell_outlined,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                validator: (v) => _validatePositivePrice(v, 'full price'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _qtyCtrl,
                label: 'Available quantity',
                icon: Icons.inventory_2_outlined,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                validator: (v) {
                  final parsed = int.tryParse((v ?? '').trim());
                  if (parsed == null || parsed < 0) {
                    return 'Enter a valid quantity (0 or more)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descCtrl,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  prefixIcon: Icon(Icons.description_outlined),
                ),
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(_isEditing ? 'Save changes' : 'Add equipment'),
              ),
              if (_isEditing) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _isSaving ? null : _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete equipment'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
