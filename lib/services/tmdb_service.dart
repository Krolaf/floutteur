import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';
import '../config/api_config.dart';

class TMDBService {
  static const String _baseUrl = ApiConfig.tmdbBaseUrl;
  static const String _apiKey = ApiConfig.tmdbApiKey;

  // Récupérer les films populaires
  static Future<List<Movie>> getPopularMovies({int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/movie/popular?api_key=$_apiKey&page=$page&language=fr-FR',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> moviesJson = data['results'];
        return moviesJson.map((json) => Movie.fromJson(json)).toList();
      } else {
        throw Exception(
          'Erreur lors du chargement des films: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  // Récupérer les films en cours de diffusion
  static Future<List<Movie>> getNowPlayingMovies({int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/movie/now_playing?api_key=$_apiKey&page=$page&language=fr-FR',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> moviesJson = data['results'];
        return moviesJson.map((json) => Movie.fromJson(json)).toList();
      } else {
        throw Exception(
          'Erreur lors du chargement des films: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  // Récupérer les films les mieux notés
  static Future<List<Movie>> getTopRatedMovies({int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/movie/top_rated?api_key=$_apiKey&page=$page&language=fr-FR',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> moviesJson = data['results'];
        return moviesJson.map((json) => Movie.fromJson(json)).toList();
      } else {
        throw Exception(
          'Erreur lors du chargement des films: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  // Rechercher des films
  static Future<List<Movie>> searchMovies(String query, {int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/search/movie?api_key=$_apiKey&query=${Uri.encodeComponent(query)}&page=$page&language=fr-FR',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> moviesJson = data['results'];
        return moviesJson.map((json) => Movie.fromJson(json)).toList();
      } else {
        throw Exception('Erreur lors de la recherche: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  // Récupérer les détails d'un film
  static Future<Movie> getMovieDetails(int movieId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/movie/$movieId?api_key=$_apiKey&language=fr-FR'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Movie.fromJson(data);
      } else {
        throw Exception(
          'Erreur lors du chargement du film: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  // Récupérer les genres de films
  static Future<Map<int, String>> getMovieGenres() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/genre/movie/list?api_key=$_apiKey&language=fr-FR'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final Map<int, String> genres = {};
        for (var genre in data['genres']) {
          genres[genre['id']] = genre['name'];
        }
        return genres;
      } else {
        throw Exception(
          'Erreur lors du chargement des genres: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }
}
