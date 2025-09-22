import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user.dart' as app_user;
import '../config/supabase_config.dart';

class AuthService {
  static final SupabaseClient _supabase = Supabase.instance.client;

  // Obtenir l'utilisateur actuel
  static app_user.User? get currentUser {
    final session = _supabase.auth.currentSession;
    if (session?.user != null) {
      return app_user.User(
        id: session!.user.id,
        email: session.user.email ?? '',
        fullName: session.user.userMetadata?['full_name'],
        avatarUrl: session.user.userMetadata?['avatar_url'],
        createdAt: DateTime.parse(session.user.createdAt),
        updatedAt: DateTime.parse(
          session.user.updatedAt ?? session.user.createdAt,
        ),
      );
    }
    return null;
  }

  // Vérifier si l'utilisateur est connecté
  static bool get isLoggedIn => currentUser != null;

  // Stream pour écouter les changements d'authentification
  static Stream<AuthState> get authStateChanges =>
      _supabase.auth.onAuthStateChange;

  // Inscription avec email et mot de passe
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: fullName != null ? {'full_name': fullName} : null,
      );

      // Si l'inscription réussit, créer un profil utilisateur
      if (response.user != null) {
        await _createUserProfile(response.user!);
      }

      return response;
    } catch (e) {
      throw Exception('Erreur lors de l\'inscription: $e');
    }
  }

  // Connexion avec email et mot de passe
  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      throw Exception('Erreur lors de la connexion: $e');
    }
  }

  // Déconnexion
  static Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      throw Exception('Erreur lors de la déconnexion: $e');
    }
  }

  // Créer un profil utilisateur dans la table users
  static Future<void> _createUserProfile(User user) async {
    try {
      await _supabase.from(SupabaseConfig.usersTable).insert({
        'id': user.id,
        'email': user.email,
        'full_name': user.userMetadata?['full_name'],
        'avatar_url': user.userMetadata?['avatar_url'],
        'created_at': DateTime.parse(user.createdAt).toIso8601String(),
        'updated_at': DateTime.parse(
          user.updatedAt ?? user.createdAt,
        ).toIso8601String(),
      });
    } catch (e) {
      // Ignorer l'erreur si l'utilisateur existe déjà
      print('Erreur lors de la création du profil: $e');
    }
  }

  // Mettre à jour le profil utilisateur
  static Future<void> updateProfile({
    String? fullName,
    String? avatarUrl,
  }) async {
    try {
      final user = currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');

      await _supabase
          .from(SupabaseConfig.usersTable)
          .update({
            'full_name': fullName ?? user.fullName,
            'avatar_url': avatarUrl ?? user.avatarUrl,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', user.id);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du profil: $e');
    }
  }

  // Réinitialiser le mot de passe
  static Future<void> resetPassword(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
    } catch (e) {
      throw Exception('Erreur lors de la réinitialisation du mot de passe: $e');
    }
  }
}
