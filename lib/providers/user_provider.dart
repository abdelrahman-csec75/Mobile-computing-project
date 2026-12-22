import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

class UserProvider extends ChangeNotifier {
  AppUser? _user;

  AppUser? get user => _user;
  bool get isAuthenticated => _user != null;
  String get firstName {
    final name = _user?.name.trim();
    if (name == null || name.isEmpty) return '';
    return name.split(' ').first;
  }

  void setUser(AppUser user) {
    _user = user;
    notifyListeners();
  }

  void clear() {
    _user = null;
    notifyListeners();
  }

  Future<void> updateName(String name) async {
    final user = _user;
    if (user == null) return;
    await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
      'name': name.trim(),
    });
    _user = user.copyWith(name: name.trim());
    notifyListeners();
  }
}
