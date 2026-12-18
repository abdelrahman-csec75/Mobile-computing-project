import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/category.dart';

class CategoryService {
  CategoryService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore,
       _auth = auth;

  final FirebaseFirestore? _firestore;
  final FirebaseAuth? _auth;

  FirebaseFirestore get firestore => _firestore ?? FirebaseFirestore.instance;
  FirebaseAuth get auth => _auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      firestore.collection('categories');

  static const List<Category> defaultCategories = [
    Category(
      id: 'c1',
      name: 'Padel Rackets',
      icon: Icons.sports_tennis,
      image: 'assets/images/categories/c1.png',
      order: 1,
    ),
    Category(
      id: 'c2',
      name: 'Balls',
      icon: Icons.sports_baseball,
      image: 'assets/images/categories/c2.png',
      order: 2,
    ),
    Category(
      id: 'c3',
      name: 'Shoes',
      icon: Icons.directions_run,
      image: 'assets/images/categories/c3.png',
      order: 3,
    ),
    Category(
      id: 'c4',
      name: 'Bags',
      icon: Icons.backpack,
      image: 'assets/images/categories/c4.png',
      order: 4,
    ),
    Category(
      id: 'c5',
      name: 'Accessories',
      icon: Icons.watch,
      image: 'assets/images/categories/c5.png',
      order: 5,
    ),
  ];

  /// Seeds the initial 5 categories into Firestore if the collection is empty.
  Future<void> seedDefaultCategoriesIfEmpty() async {
    final existing = await _collection.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final batch = firestore.batch();
    for (final category in defaultCategories) {
      batch.set(_collection.doc(category.id), {
        ...category.toFirestore(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  /// Streams all categories from Firestore sorted by [Category.order], then name.
  Stream<List<Category>> watchCategories() {
    return _collection.snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => Category.fromFirestore(id: doc.id, data: doc.data()))
          .toList();
      list.sort((a, b) {
        final orderCmp = (a.order ?? 999999).compareTo(b.order ?? 999999);
        if (orderCmp != 0) return orderCmp;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
      return list;
    });
  }

  /// Creates a new category in Firestore with an incrementing `c<N>` ID.
  Future<Category> createCategory({
    required String name,
    required IconData icon,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Category name cannot be empty.');
    }

    final snapshot = await _collection.get();
    final existingCategories = snapshot.docs
        .map((doc) => Category.fromFirestore(id: doc.id, data: doc.data()))
        .toList();

    final duplicate = existingCategories.any(
      (c) => c.name.toLowerCase() == trimmed.toLowerCase(),
    );
    if (duplicate) {
      throw StateError('A category named "$trimmed" already exists.');
    }

    var maxIdNum = 0;
    var maxOrder = existingCategories.length;
    final idRegex = RegExp(r'^c(\d+)$');

    for (final c in existingCategories) {
      final match = idRegex.firstMatch(c.id);
      if (match != null) {
        final parsed = int.tryParse(match.group(1)!) ?? 0;
        if (parsed > maxIdNum) maxIdNum = parsed;
      }
      if (c.order != null && c.order! > maxOrder) {
        maxOrder = c.order!;
      }
    }

    final nextId = 'c${maxIdNum + 1}';
    final nextOrder = maxOrder + 1;
    final category = Category(
      id: nextId,
      name: trimmed,
      icon: icon,
      order: nextOrder,
    );

    await _collection.doc(nextId).set({
      ...category.toFirestore(createdBy: auth.currentUser?.uid),
      'createdAt': FieldValue.serverTimestamp(),
    });

    return category;
  }
}
