import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/favorite.dart';
import '../models/movie.dart';
import '../config/supabase_config.dart';
import 'auth_service.dart';

class FavoriteService {
  static final SupabaseClient _supabase = Supabase.instance.client;

  // Ajouter un film aux favoris
  static Future<void> addToFavorites(Movie movie) async {
    try {
      final user = AuthService.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');

      // Vérifier si le film est déjà en favori
      final existingFavorite = await _supabase
          .from(SupabaseConfig.favoritesTable)
          .select()
          .eq('user_id', user.id)
          .eq('movie_id', movie.id)
          .maybeSingle();

      if (existingFavorite != null) {
        throw Exception('Ce film est déjà dans vos favoris');
      }

      // Ajouter le film aux favoris
      await _supabase.from(SupabaseConfig.favoritesTable).insert({
        'user_id': user.id,
        'movie_id': movie.id,
        'movie_title': movie.title,
        'movie_poster_path': movie.posterPath,
        'movie_backdrop_path': movie.backdropPath,
        'movie_vote_average': movie.voteAverage,
        'movie_release_date': movie.releaseDate,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Erreur lors de l\'ajout aux favoris: $e');
    }
  }

  // Retirer un film des favoris
  static Future<void> removeFromFavorites(int movieId) async {
    try {
      final user = AuthService.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');

      await _supabase
          .from(SupabaseConfig.favoritesTable)
          .delete()
          .eq('user_id', user.id)
          .eq('movie_id', movieId);
    } catch (e) {
      throw Exception('Erreur lors de la suppression des favoris: $e');
    }
  }

  // Vérifier si un film est en favori
  static Future<bool> isFavorite(int movieId) async {
    try {
      final user = AuthService.currentUser;
      if (user == null) return false;

      final favorite = await _supabase
          .from(SupabaseConfig.favoritesTable)
          .select()
          .eq('user_id', user.id)
          .eq('movie_id', movieId)
          .maybeSingle();

      return favorite != null;
    } catch (e) {
      return false;
    }
  }

  // Obtenir tous les favoris de l'utilisateur
  static Future<List<Favorite>> getUserFavorites() async {
    try {
      final user = AuthService.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');

      final response = await _supabase
          .from(SupabaseConfig.favoritesTable)
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      return (response as List).map((json) => Favorite.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des favoris: $e');
    }
  }

  // Obtenir les favoris sous forme de films
  static Future<List<Movie>> getUserFavoriteMovies() async {
    try {
      final favorites = await getUserFavorites();
      return favorites.map((favorite) => favorite.toMovie()).toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des films favoris: $e');
    }
  }

  // Stream pour écouter les changements de favoris
  static Stream<List<Favorite>> watchUserFavorites() {
    final user = AuthService.currentUser;
    if (user == null) {
      return Stream.value([]);
    }

    return _supabase
        .from(SupabaseConfig.favoritesTable)
        .stream(primaryKey: ['id'])
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => Favorite.fromJson(json)).toList());
  }
}
