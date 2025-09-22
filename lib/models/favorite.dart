import 'movie.dart';

class Favorite {
  final String id;
  final String userId;
  final int movieId;
  final String movieTitle;
  final String? moviePosterPath;
  final String? movieBackdropPath;
  final double movieVoteAverage;
  final String movieReleaseDate;
  final DateTime createdAt;

  Favorite({
    required this.id,
    required this.userId,
    required this.movieId,
    required this.movieTitle,
    this.moviePosterPath,
    this.movieBackdropPath,
    required this.movieVoteAverage,
    required this.movieReleaseDate,
    required this.createdAt,
  });

  factory Favorite.fromJson(Map<String, dynamic> json) {
    return Favorite(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      movieId: json['movie_id'] ?? 0,
      movieTitle: json['movie_title'] ?? '',
      moviePosterPath: json['movie_poster_path'],
      movieBackdropPath: json['movie_backdrop_path'],
      movieVoteAverage: (json['movie_vote_average'] ?? 0.0).toDouble(),
      movieReleaseDate: json['movie_release_date'] ?? '',
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'movie_id': movieId,
      'movie_title': movieTitle,
      'movie_poster_path': moviePosterPath,
      'movie_backdrop_path': movieBackdropPath,
      'movie_vote_average': movieVoteAverage,
      'movie_release_date': movieReleaseDate,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Convertir un Favorite en Movie pour l'affichage
  Movie toMovie() {
    return Movie(
      id: movieId,
      title: movieTitle,
      overview: '', // Pas d'overview dans les favoris
      posterPath: moviePosterPath,
      backdropPath: movieBackdropPath,
      voteAverage: movieVoteAverage,
      releaseDate: movieReleaseDate,
      genreIds: [], // Pas de genres dans les favoris
    );
  }
}
