class Movie {
  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final double voteAverage;
  final String releaseDate;
  final List<int> genreIds;
  final int? runtime;
  final List<String>? genres;
  final String? tagline;
  final String? status;
  final String? originalLanguage;
  final int? voteCount;
  final double? popularity;

  Movie({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    required this.voteAverage,
    required this.releaseDate,
    required this.genreIds,
    this.runtime,
    this.genres,
    this.tagline,
    this.status,
    this.originalLanguage,
    this.voteCount,
    this.popularity,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] ?? 0,
      title: json['title'] ?? json['name'] ?? 'Titre inconnu',
      overview: json['overview'] ?? 'Aucune description disponible',
      posterPath: json['poster_path'],
      backdropPath: json['backdrop_path'],
      voteAverage: (json['vote_average'] ?? 0.0).toDouble(),
      releaseDate: json['release_date'] ?? json['first_air_date'] ?? '',
      genreIds: List<int>.from(json['genre_ids'] ?? []),
      runtime: json['runtime'],
      genres: json['genres'] != null
          ? (json['genres'] as List).map((g) => g['name'] as String).toList()
          : null,
      tagline: json['tagline'],
      status: json['status'],
      originalLanguage: json['original_language'],
      voteCount: json['vote_count'],
      popularity: json['popularity']?.toDouble(),
    );
  }

  String get fullPosterUrl =>
      posterPath != null ? 'https://image.tmdb.org/t/p/w500$posterPath' : '';

  String get fullBackdropUrl => backdropPath != null
      ? 'https://image.tmdb.org/t/p/w1280$backdropPath'
      : '';

  String get formattedRuntime {
    if (runtime == null) return 'Durée inconnue';
    final hours = runtime! ~/ 60;
    final minutes = runtime! % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}min';
    } else {
      return '${minutes}min';
    }
  }

  String get formattedReleaseDate {
    if (releaseDate.isEmpty) return 'Date inconnue';
    try {
      final date = DateTime.parse(releaseDate);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return releaseDate;
    }
  }

  String get genresText {
    if (genres == null || genres!.isEmpty) return 'Genre inconnu';
    return genres!.join(', ');
  }
}
