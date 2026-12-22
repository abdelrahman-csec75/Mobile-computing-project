import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RentalService {
  RentalService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  CollectionReference<Map<String, dynamic>> get _rentals =>
      _firestore.collection('rentals');

  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>> watchRentals() =>
      _rentals
          .orderBy('rentedAt', descending: true)
          .snapshots()
          .map((snapshot) => snapshot.docs);

  Future<void> createRental({
    required List<Map<String, dynamic>> items,
    required double total,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in before submitting a rental.');
    if (items.isEmpty) throw ArgumentError('A rental must contain items.');
    await _rentals.add({
      'playerId': user.uid,
      'playerName': user.displayName ?? user.email ?? 'Player',
      'items': items,
      'total': total,
      'status': 'active',
      'rentedAt': FieldValue.serverTimestamp(),
      'returnedAt': null,
    });
  }

  Future<void> markReturned(String rentalId) => _rentals.doc(rentalId).update({
    'status': 'returned',
    'returnedAt': FieldValue.serverTimestamp(),
  });
}
