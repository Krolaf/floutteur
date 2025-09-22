import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:floutteur/screens/favorite.dart';
import 'package:floutteur/screens/home.dart';
import 'package:floutteur/models/movie.dart';
import 'package:floutteur/services/favorite_service.dart';
import 'package:floutteur/services/tmdb_service.dart';
import 'package:floutteur/providers/auth_provider.dart';

class ProductScreen extends StatefulWidget {
  final Movie movie;

  const ProductScreen({super.key, required this.movie});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  bool _isFavorite = false;
  bool _isLoading = false;
  bool _isLoadingDetails = true;
  Movie? _detailedMovie;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
    _loadMovieDetails();
  }

  Future<void> _loadMovieDetails() async {
    try {
      setState(() {
        _isLoadingDetails = true;
        _errorMessage = null;
      });

      final detailedMovie = await TMDBService.getMovieDetails(widget.movie.id);
      setState(() {
        _detailedMovie = detailedMovie;
        _isLoadingDetails = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoadingDetails = false;
      });
    }
  }

  Future<void> _checkFavoriteStatus() async {
    try {
      final isFavorite = await FavoriteService.isFavorite(widget.movie.id);
      if (mounted) {
        setState(() {
          _isFavorite = isFavorite;
        });
      }
    } catch (e) {
      // Ignorer les erreurs silencieusement
    }
  }

  Future<void> _toggleFavorite() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isLoggedIn) {
      _showLoginDialog();
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (_isFavorite) {
        await FavoriteService.removeFromFavorites(widget.movie.id);
        setState(() => _isFavorite = false);
        _showSnackBar('Film retiré des favoris', Colors.orange);
      } else {
        await FavoriteService.addToFavorites(widget.movie);
        setState(() => _isFavorite = true);
        _showSnackBar('Film ajouté aux favoris', Colors.green);
      }
    } catch (e) {
      _showSnackBar(e.toString().replaceFirst('Exception: ', ''), Colors.red);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showLoginDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          'Connexion requise',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Vous devez être connecté pour ajouter des films aux favoris.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Annuler',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Naviguer vers l'écran de connexion
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              'Se connecter',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final movie = _detailedMovie ?? widget.movie;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du film', style: TextStyle(fontSize: 24)),
        backgroundColor: const Color.fromARGB(98, 187, 48, 48),
        toolbarHeight: 50,
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _toggleFavorite,
            icon: _isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Icon(
                    _isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: _isFavorite ? Colors.red : Colors.white,
                    size: 28,
                  ),
          ),
        ],
      ),
      body: _isLoadingDetails
          ? const Center(child: CircularProgressIndicator(color: Colors.red))
          : _errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 50),
                  const SizedBox(height: 10),
                  Text(
                    'Erreur de chargement',
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _loadMovieDetails,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image de fond
                  if (movie.backdropPath != null)
                    Container(
                      height: 300,
                      width: double.infinity,
                      child: CachedNetworkImage(
                        imageUrl: movie.fullBackdropUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Colors.grey[800],
                          child: const Center(
                            child: CircularProgressIndicator(color: Colors.red),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey[800],
                          child: const Icon(
                            Icons.movie,
                            color: Colors.grey,
                            size: 100,
                          ),
                        ),
                      ),
                    ),

                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Titre et note
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Affiche du film
                            if (movie.posterPath != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: CachedNetworkImage(
                                  imageUrl: movie.fullPosterUrl,
                                  width: 120,
                                  height: 180,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    width: 120,
                                    height: 180,
                                    color: Colors.grey[800],
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                        color: Colors.red,
                                      ),
                                    ),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Container(
                                        width: 120,
                                        height: 180,
                                        color: Colors.grey[800],
                                        child: const Icon(
                                          Icons.movie,
                                          color: Colors.grey,
                                          size: 50,
                                        ),
                                      ),
                                ),
                              ),

                            const SizedBox(width: 16),

                            // Informations du film
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    movie.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  // Tagline
                                  if (movie.tagline != null &&
                                      movie.tagline!.isNotEmpty)
                                    Text(
                                      movie.tagline!,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 16,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),

                                  const SizedBox(height: 12),

                                  // Note et vote count
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        movie.voteAverage.toStringAsFixed(1),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '(${movie.voteCount ?? 0} votes)',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Informations détaillées
                        _buildInfoSection('Résumé', movie.overview),

                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: _buildInfoItem(
                                'Date de sortie',
                                movie.formattedReleaseDate,
                              ),
                            ),
                            Expanded(
                              child: _buildInfoItem(
                                'Durée',
                                movie.formattedRuntime,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        _buildInfoItem('Genres', movie.genresText),

                        if (movie.originalLanguage != null) ...[
                          const SizedBox(height: 16),
                          _buildInfoItem(
                            'Langue originale',
                            movie.originalLanguage!.toUpperCase(),
                          ),
                        ],

                        if (movie.status != null) ...[
                          const SizedBox(height: 16),
                          _buildInfoItem('Statut', movie.status!),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
      backgroundColor: const Color.fromARGB(103, 0, 0, 0),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.white70,
        onTap: (index) {
          if (index == 0) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const FavoriteScreen()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: 'favorite'),
        ],
      ),
    );
  }

  Widget _buildInfoSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 16,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16)),
      ],
    );
  }
}
