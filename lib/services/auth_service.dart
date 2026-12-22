import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

class AuthService {
  AuthService({this._auth, this._firestore});

  final FirebaseAuth? _auth;
  final FirebaseFirestore? _firestore;

  FirebaseAuth get auth => _auth ?? FirebaseAuth.instance;
  FirebaseFirestore get firestore => _firestore ?? FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => auth.authStateChanges();

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required DateTime birthdate,
    required String role,
  }) async {
    if (role != 'player' && role != 'owner') {
      throw ArgumentError('Role must be player or owner');
    }

    final credential = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = credential.user!.uid;
    final user = AppUser(
      uid: uid,
      name: name.trim(),
      email: email.trim(),
      birthdate: birthdate,
      role: role,
    );

    try {
      await firestore.collection('users').doc(uid).set({
        'name': user.name,
        'email': user.email,
        'birthdate': Timestamp.fromDate(user.birthdate),
        'role': user.role,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      await credential.user!.delete();
      rethrow;
    }
    return user;
  }

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = credential.user!.uid;
    final document = await firestore.collection('users').doc(uid).get();
    if (!document.exists || document.data() == null) {
      await auth.signOut();
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'not-found',
        message: 'No user profile found in Firestore.',
      );
    }
    return AppUser.fromFirestore(uid: uid, data: document.data()!);
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw FirebaseAuthException(
        code: 'no-current-user',
        message: 'You must be logged in to change your password.',
      );
    }

    final credential = EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  }

  Future<void> signOut() async {
    await auth.signOut();
  }

  Future<AppUser?> loadCurrentUser() async {
    final firebaseUser = auth.currentUser;
    if (firebaseUser == null) return null;
    final document = await firestore
        .collection('users')
        .doc(firebaseUser.uid)
        .get();
    if (!document.exists || document.data() == null) return null;
    return AppUser.fromFirestore(uid: firebaseUser.uid, data: document.data()!);
  }
}
