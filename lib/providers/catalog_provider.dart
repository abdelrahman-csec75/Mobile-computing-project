import 'dart:async';

import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/equipment.dart';
import '../services/category_service.dart';
import '../services/equipment_service.dart';

class CatalogProvider extends ChangeNotifier {
  CatalogProvider({
    CategoryService? categoryService,
    EquipmentService? equipmentService,
  }) : _categoryService = categoryService ?? CategoryService(),
       _equipmentService = equipmentService ?? EquipmentService();

  final CategoryService _categoryService;
  final EquipmentService _equipmentService;

  StreamSubscription<List<Category>>? _categoriesSub;
  StreamSubscription<List<Equipment>>? _equipmentSub;

  List<Category> _categories = const [];
  bool _isLoadingCategories = false;
  String? _categoriesError;
  bool _categoriesSyncStarted = false;

  List<Equipment> _equipment = const [];
  bool _isLoadingEquipment = false;
  String? _equipmentError;
  bool _equipmentSyncStarted = false;

  List<Category> get categories => _categories;
  bool get isLoadingCategories => _isLoadingCategories;
  String? get categoriesError => _categoriesError;

  List<Equipment> get equipment => _equipment;
  bool get isLoadingEquipment => _isLoadingEquipment;
  String? get equipmentError => _equipmentError;

  Future<void> startCatalogSync({bool force = false}) async {
    await Future.wait([
      startCategoriesSync(force: force, includeEquipment: false),
      startEquipmentSync(force: force),
    ]);
  }

  Future<void> startCategoriesSync({
    bool force = false,
    bool includeEquipment = true,
  }) async {
    if (includeEquipment) {
      unawaited(startEquipmentSync(force: force));
    }

    if (_categoriesSyncStarted && !force) return;
    _categoriesSyncStarted = true;
    _isLoadingCategories = true;
    _categoriesError = null;
    notifyListeners();

    try {
      await _categoryService.seedDefaultCategoriesIfEmpty();
    } catch (_) {
      // Keep going so read-only users can still stream existing categories.
    }

    await _categoriesSub?.cancel();
    _categoriesSub = _categoryService.watchCategories().listen(
      (items) {
        _categories = items;
        _isLoadingCategories = false;
        _categoriesError = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoadingCategories = false;
        _categoriesError = error.toString();
        notifyListeners();
      },
    );
  }

  Future<void> startEquipmentSync({bool force = false}) async {
    if (_equipmentSyncStarted && !force) return;
    _equipmentSyncStarted = true;
    _isLoadingEquipment = true;
    _equipmentError = null;
    notifyListeners();

    try {
      await _equipmentService.seedDefaultEquipmentIfEmpty();
    } catch (_) {
      // Keep going so read-only users can still stream existing equipment.
    }

    await _equipmentSub?.cancel();
    _equipmentSub = _equipmentService.watchEquipment().listen(
      (items) {
        _equipment = items;
        _isLoadingEquipment = false;
        _equipmentError = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoadingEquipment = false;
        _equipmentError = error.toString();
        notifyListeners();
      },
    );
  }

  void stopCategoriesSync() {
    stopCatalogSync();
  }

  void stopCatalogSync() {
    _categoriesSub?.cancel();
    _categoriesSub = null;
    _categoriesSyncStarted = false;
    _categories = const [];
    _isLoadingCategories = false;
    _categoriesError = null;

    _equipmentSub?.cancel();
    _equipmentSub = null;
    _equipmentSyncStarted = false;
    _equipment = const [];
    _isLoadingEquipment = false;
    _equipmentError = null;

    notifyListeners();
  }

  Future<Category> createCategory({
    required String name,
    required IconData icon,
  }) async {
    return _categoryService.createCategory(name: name, icon: icon);
  }

  Future<Equipment> createEquipment({
    required String name,
    required String categoryId,
    required double rentalPrice,
    required double fullPrice,
    required int availableQty,
    required String image,
    String description = '',
    String barcode = '',
  }) async {
    return _equipmentService.createEquipment(
      name: name,
      categoryId: categoryId,
      rentalPrice: rentalPrice,
      fullPrice: fullPrice,
      availableQty: availableQty,
      image: image,
      description: description,
      barcode: barcode,
    );
  }

  Future<void> updateEquipment({
    required String id,
    required double rentalPrice,
    required double fullPrice,
    String? name,
    String? categoryId,
    int? availableQty,
    String? description,
    String? image,
  }) async {
    return _equipmentService.updateEquipment(
      id: id,
      rentalPrice: rentalPrice,
      fullPrice: fullPrice,
      name: name,
      categoryId: categoryId,
      availableQty: availableQty,
      description: description,
      image: image,
    );
  }

  Future<void> deleteEquipment(String id) async {
    return _equipmentService.deleteEquipment(id);
  }

  String _query = '';
  String get query => _query;

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  Category categoryOf(String id) {
    for (final c in _categories) {
      if (c.id == id) return c;
    }
    for (final c in CategoryService.defaultCategories) {
      if (c.id == id) return c;
    }
    return Category(id: id, name: 'Other', icon: Icons.category_outlined);
  }

  @override
  void dispose() {
    _categoriesSub?.cancel();
    _equipmentSub?.cancel();
    super.dispose();
  }

  List<Equipment> byCategory(String categoryId) =>
      _equipment.where((e) => e.categoryId == categoryId).toList();

  List<Equipment> get results {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return _equipment.where((e) {
      return e.name.toLowerCase().contains(q) ||
          categoryOf(e.categoryId).name.toLowerCase().contains(q) ||
          e.barcode.contains(q);
    }).toList();
  }
}
