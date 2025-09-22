import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user.dart' as app_user;
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  app_user.User? _user;
  bool _isLoading = true;

  app_user.User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;

  AuthProvider() {
    _initializeAuth();
  }

  void _initializeAuth() {
    // Écouter les changements d'authentification
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final AuthChangeEvent event = data.event;
      final Session? session = data.session;

      print('Auth state change: $event');
      print('Session: ${session?.user.email}');

      if (event == AuthChangeEvent.signedIn && session != null) {
        _user = app_user.User(
          id: session.user.id,
          email: session.user.email ?? '',
          fullName: session.user.userMetadata?['full_name'],
          avatarUrl: session.user.userMetadata?['avatar_url'],
          createdAt: DateTime.parse(session.user.createdAt),
          updatedAt: DateTime.parse(
            session.user.updatedAt ?? session.user.createdAt,
          ),
        );
        print('User signed in: ${_user?.email}');
      } else if (event == AuthChangeEvent.signedOut) {
        _user = null;
        print('User signed out');
      }

      _isLoading = false;
      print('Notifying listeners - isLoggedIn: $isLoggedIn');
      notifyListeners();
    });

    // Vérifier l'état initial
    _checkInitialAuth();
  }

  void _checkInitialAuth() {
    final currentUser = AuthService.currentUser;
    if (currentUser != null) {
      _user = currentUser;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    try {
      _isLoading = true;
      notifyListeners();

      await AuthService.signIn(email: email, password: password);
      // L'utilisateur sera mis à jour via le listener
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> signUp(String email, String password, {String? fullName}) async {
    try {
      _isLoading = true;
      notifyListeners();

      await AuthService.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );
      // L'utilisateur sera mis à jour via le listener
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      print('Starting sign out process...');
      _isLoading = true;
      notifyListeners();

      await AuthService.signOut();
      print('AuthService.signOut() completed');
      // L'utilisateur sera mis à jour via le listener
    } catch (e) {
      print('Error during sign out: $e');
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateProfile({String? fullName, String? avatarUrl}) async {
    try {
      await AuthService.updateProfile(fullName: fullName, avatarUrl: avatarUrl);

      // Mettre à jour l'utilisateur local
      if (_user != null) {
        _user = app_user.User(
          id: _user!.id,
          email: _user!.email,
          fullName: fullName ?? _user!.fullName,
          avatarUrl: avatarUrl ?? _user!.avatarUrl,
          createdAt: _user!.createdAt,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }
}
