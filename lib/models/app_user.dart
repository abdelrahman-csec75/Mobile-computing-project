import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String name;
  final String email;
  final DateTime birthdate;
  final String role; // player | owner

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.birthdate,
    required this.role,
  });

  factory AppUser.fromFirestore({
    required String uid,
    required Map<String, dynamic> data,
  }) {
    final birthdate = data['birthdate'];
    final rawRole = (data['role'] as String? ?? 'player').toLowerCase();

    return AppUser(
      uid: uid,
      name: (data['name'] as String? ?? '').trim(),
      email: (data['email'] as String? ?? '').trim(),
      birthdate: birthdate is Timestamp
          ? birthdate.toDate()
          : DateTime.tryParse(data['birthdate']?.toString() ?? '') ??
                DateTime(2000),
      role: rawRole == 'owner' ? 'owner' : 'player',
    );
  }

  AppUser copyWith({String? name, String? role}) => AppUser(
    uid: uid,
    name: name ?? this.name,
    email: email,
    birthdate: birthdate,
    role: role ?? this.role,
  );
}
