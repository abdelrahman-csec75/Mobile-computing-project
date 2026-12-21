import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/equipment.dart';

class EquipmentService {
  EquipmentService({this._firestore, this._auth});

  final FirebaseFirestore? _firestore;
  final FirebaseAuth? _auth;

  FirebaseFirestore get firestore => _firestore ?? FirebaseFirestore.instance;
  FirebaseAuth get auth => _auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      firestore.collection('equipment');

  static const List<Equipment> defaultEquipment = [
    Equipment(
      id: 'e1',
      name: 'Bullpadel Vertex 04',
      categoryId: 'c1',
      price: 220,
      fullPrice: 8500,
      availableQty: 6,
      barcode: '6221000000011',
      description:
          'Power-oriented racket with a diamond shape and a firm feel. Great for aggressive players.',
      image: 'assets/images/products/e1.png',
    ),
    Equipment(
      id: 'e2',
      name: 'Nox AT10 Luxury',
      categoryId: 'c1',
      price: 200,
      fullPrice: 7800,
      availableQty: 5,
      barcode: '6221000000012',
      description:
          'Balanced racket with a comfortable sweet spot, suitable for all-round play.',
      image: 'assets/images/products/e2.png',
    ),
    Equipment(
      id: 'e3',
      name: 'Adidas Metalbone 3.3',
      categoryId: 'c1',
      price: 240,
      fullPrice: 9200,
      availableQty: 4,
      barcode: '6221000000013',
      description: 'Lightweight racket built for speed and strong smashes.',
      image: 'assets/images/products/e3.png',
    ),
    Equipment(
      id: 'e4',
      name: 'Babolat Technical Viper',
      categoryId: 'c1',
      price: 210,
      fullPrice: 8200,
      availableQty: 3,
      barcode: '6221000000014',
      description:
          'Control-focused racket with a round head, ideal for defensive and technical play.',
      image: 'assets/images/products/e4.png',
    ),
    Equipment(
      id: 'e5',
      name: 'HEAD Delta Pro',
      categoryId: 'c1',
      price: 190,
      fullPrice: 7200,
      availableQty: 7,
      barcode: '6221000000015',
      description:
          'Easy-to-handle racket recommended for beginners and intermediate players.',
      image: 'assets/images/products/e5.png',
    ),
    Equipment(
      id: 'e6',
      name: 'Head Pro S Balls (3 pack)',
      categoryId: 'c2',
      price: 45,
      fullPrice: 220,
      availableQty: 20,
      barcode: '6221000000021',
      description: 'Tube of three pressurized padel balls with consistent bounce.',
      image: 'assets/images/products/e6.png',
    ),
    Equipment(
      id: 'e7',
      name: 'Bullpadel Premium Pro Balls',
      categoryId: 'c2',
      price: 50,
      fullPrice: 250,
      availableQty: 15,
      barcode: '6221000000022',
      description: 'Tournament-grade balls with a durable felt.',
      image: 'assets/images/products/e7.png',
    ),
    Equipment(
      id: 'e8',
      name: 'Dunlop Padel Balls',
      categoryId: 'c2',
      price: 40,
      fullPrice: 200,
      availableQty: 25,
      barcode: '6221000000023',
      description: 'Reliable everyday balls for training and casual matches.',
      image: 'assets/images/products/e8.png',
    ),
    Equipment(
      id: 'e9',
      name: 'Adidas Adipower Shoes',
      categoryId: 'c3',
      price: 150,
      fullPrice: 3600,
      availableQty: 8,
      barcode: '6221000000031',
      description: 'Court shoes with a herringbone sole for grip and stability.',
      image: 'assets/images/products/e9.png',
    ),
    Equipment(
      id: 'e10',
      name: 'Asics Gel-Padel Pro',
      categoryId: 'c3',
      price: 140,
      fullPrice: 3400,
      availableQty: 6,
      barcode: '6221000000032',
      description: 'Cushioned shoes designed for quick lateral movement.',
      image: 'assets/images/products/e10.png',
    ),
    Equipment(
      id: 'e11',
      name: 'Bullpadel Paletero Bag',
      categoryId: 'c4',
      price: 90,
      fullPrice: 2400,
      availableQty: 5,
      barcode: '6221000000041',
      description: 'Spacious bag that fits two rackets, shoes and accessories.',
      image: 'assets/images/products/e11.png',
    ),
    Equipment(
      id: 'e12',
      name: 'Nox Pro Racket Bag',
      categoryId: 'c4',
      price: 80,
      fullPrice: 2100,
      availableQty: 4,
      barcode: '6221000000042',
      description: 'Compact racket bag with a padded main compartment.',
      image: 'assets/images/products/e12.png',
    ),
    Equipment(
      id: 'e13',
      name: 'Overgrip Set (3 pcs)',
      categoryId: 'c5',
      price: 25,
      fullPrice: 160,
      availableQty: 30,
      barcode: '6221000000051',
      description: 'Sweat-absorbing overgrips for a secure hold.',
      image: 'assets/images/products/e13.png',
    ),
    Equipment(
      id: 'e14',
      name: 'Wristbands Pair',
      categoryId: 'c5',
      price: 20,
      fullPrice: 140,
      availableQty: 25,
      barcode: '6221000000052',
      description: 'Soft cotton wristbands to keep your hands dry.',
      image: 'assets/images/products/e14.png',
    ),
    Equipment(
      id: 'e15',
      name: 'Racket Protector Tape',
      categoryId: 'c5',
      price: 15,
      fullPrice: 120,
      availableQty: 40,
      barcode: '6221000000053',
      description: 'Protective tape for the racket frame.',
      image: 'assets/images/products/e15.png',
    ),
  ];

  /// Seeds the initial 15 equipment items into Firestore if empty.
  Future<void> seedDefaultEquipmentIfEmpty() async {
    final existing = await _collection.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final batch = firestore.batch();
    for (final item in defaultEquipment) {
      batch.set(_collection.doc(item.id), {
        ...item.toFirestore(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  /// Streams all equipment from Firestore sorted by numeric `e<N>` ID, then name.
  Stream<List<Equipment>> watchEquipment() {
    return _collection.snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => Equipment.fromFirestore(id: doc.id, data: doc.data()))
          .toList();
      final idRegex = RegExp(r'^e(\d+)$');
      list.sort((a, b) {
        final aMatch = idRegex.firstMatch(a.id);
        final bMatch = idRegex.firstMatch(b.id);
        if (aMatch != null && bMatch != null) {
          return int.parse(aMatch.group(1)!).compareTo(
            int.parse(bMatch.group(1)!),
          );
        }
        if (aMatch != null) return -1;
        if (bMatch != null) return 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
      return list;
    });
  }

  /// Creates a new equipment item in Firestore with an incrementing `e<N>` ID
  /// and static 1-week rental duration.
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
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError('Equipment name cannot be empty.');
    }
    if (rentalPrice <= 0) {
      throw ArgumentError('Rental cost must be greater than 0.');
    }
    if (fullPrice <= 0) {
      throw ArgumentError('Full price must be greater than 0.');
    }
    if (availableQty < 0) {
      throw ArgumentError('Quantity cannot be negative.');
    }

    final snapshot = await _collection.get();
    var maxIdNum = 0;
    final idRegex = RegExp(r'^e(\d+)$');
    for (final doc in snapshot.docs) {
      final match = idRegex.firstMatch(doc.id);
      if (match != null) {
        final parsed = int.tryParse(match.group(1)!) ?? 0;
        if (parsed > maxIdNum) maxIdNum = parsed;
      }
    }

    final nextNum = maxIdNum + 1;
    final nextId = 'e$nextNum';
    final resolvedBarcode = barcode.trim().isNotEmpty
        ? barcode.trim()
        : '6221000000${nextNum.toString().padLeft(3, '0')}';

    final equipment = Equipment(
      id: nextId,
      name: trimmedName,
      categoryId: categoryId.trim(),
      price: rentalPrice,
      fullPrice: fullPrice,
      rentalDurationDays: Equipment.staticRentalDurationDays,
      availableQty: availableQty,
      barcode: resolvedBarcode,
      description: description.trim(),
      image: image.trim(),
    );

    await _collection.doc(nextId).set({
      ...equipment.toFirestore(
        createdBy: auth.currentUser?.uid,
        updatedBy: auth.currentUser?.uid,
      ),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return equipment;
  }

  /// Updates an existing equipment item in Firestore.
  /// Rental duration remains static at 1 week (7 days).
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
    if (rentalPrice <= 0) {
      throw ArgumentError('Rental cost must be greater than 0.');
    }
    if (fullPrice <= 0) {
      throw ArgumentError('Full price must be greater than 0.');
    }
    if (availableQty != null && availableQty < 0) {
      throw ArgumentError('Quantity cannot be negative.');
    }

    final payload = <String, dynamic>{
      'price': rentalPrice,
      'fullPrice': fullPrice,
      'rentalDurationDays': Equipment.staticRentalDurationDays,
      'rentalDuration': Equipment.staticRentalDurationLabel,
      'updatedAt': FieldValue.serverTimestamp(),
      'updatedBy': ?auth.currentUser?.uid,
      if (name != null) 'name': name.trim(),
      if (categoryId != null) 'categoryId': categoryId.trim(),
      'availableQty': ?availableQty,
      if (description != null) 'description': description.trim(),
      if (image != null) 'image': image.trim(),
    };

    await _collection.doc(id).update(payload);
  }

  /// Deletes an equipment item from Firestore by document [id].
  Future<void> deleteEquipment(String id) async {
    await _collection.doc(id).delete();
  }
}
