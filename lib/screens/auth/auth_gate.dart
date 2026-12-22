import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../providers/catalog_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/auth_service.dart';
import '../player/main_shell.dart';
import 'login_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final AuthService _authService = AuthService();
  String? _loadedUid;

  @override
  void initState() {
    super.initState();
    _applyRememberMe();
  }

  Future<void> _applyRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    final rememberMe = prefs.getBool('remember_me') ?? false;
    if (!rememberMe && _authService.auth.currentUser != null) {
      await _authService.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      builder: (context, snapshot) {
        final firebaseUser = snapshot.data;
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (firebaseUser == null) {
          _loadedUid = null;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              context.read<UserProvider>().clear();
              context.read<CatalogProvider>().stopCategoriesSync();
            }
          });
          return const LoginScreen();
        }

        if (_loadedUid != firebaseUser.uid) {
          _loadedUid = firebaseUser.uid;
          Future.microtask(() async {
            try {
              final user = await _authService.loadCurrentUser();
              if (!context.mounted) return;
              if (user != null) {
                context.read<UserProvider>().setUser(user);
                context.read<CatalogProvider>().startCategoriesSync();
              } else {
                await _authService.signOut();
              }
            } catch (_) {
              if (!context.mounted) return;
              context.read<UserProvider>().clear();
              context.read<CatalogProvider>().stopCategoriesSync();
              await _authService.signOut();
            }
          });
        }

        final user = context.watch<UserProvider>().user;
        if (user?.uid != firebaseUser.uid) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return const MainShell();
      },
    );
  }
}
