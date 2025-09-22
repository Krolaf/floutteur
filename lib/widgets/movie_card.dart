import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../services/favorite_service.dart';
import '../providers/auth_provider.dart';

class MovieCard extends StatefulWidget {
  final String? imagePath;
  final String? imageUrl;
  final String title;
  final Widget? destination;
  final Movie? movie;
  final bool showFavoriteButton;

  const MovieCard({
    Key? key,
    this.imagePath,
    this.imageUrl,
    required this.title,
    this.destination,
    this.movie,
    this.showFavoriteButton = true,
  }) : super(key: key);

  @override
  State<MovieCard> createState() => _MovieCardState();
}

class _MovieCardState extends State<MovieCard> {
  bool _isFavorite = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.movie != null && widget.showFavoriteButton) {
      _checkFavoriteStatus();
    }
  }

  Future<void> _checkFavoriteStatus() async {
    if (widget.movie == null) return;
    
    try {
      final isFavorite = await FavoriteService.isFavorite(widget.movie!.id);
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
    if (widget.movie == null) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isLoggedIn) {
      _showLoginDialog();
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (_isFavorite) {
        await FavoriteService.removeFromFavorites(widget.movie!.id);
        setState(() => _isFavorite = false);
        _showSnackBar('Film retiré des favoris', Colors.orange);
      } else {
        await FavoriteService.addToFavorites(widget.movie!);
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
            child: const Text('Annuler', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Naviguer vers l'écran de connexion
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Se connecter', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (widget.destination != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => widget.destination!),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Card(
          color: Colors.grey[900],
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: _buildImage(),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (widget.movie != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              widget.movie!.voteAverage.toStringAsFixed(1),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.movie!.releaseDate.isNotEmpty
                              ? widget.movie!.releaseDate.substring(0, 4)
                              : 'Année inconnue',
                          style: const TextStyle(color: Colors.white60, fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (widget.showFavoriteButton && widget.movie != null)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.red,
                            strokeWidth: 2,
                          ),
                        )
                      : IconButton(
                          onPressed: _toggleFavorite,
                          icon: Icon(
                            _isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: _isFavorite ? Colors.red : Colors.white70,
                            size: 28,
                          ),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    // Priorité: imageUrl (TMDB) > imagePath (local)
    if (widget.imageUrl != null && widget.imageUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: widget.imageUrl!,
        width: 120,
        height: 180,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          width: 120,
          height: 180,
          color: Colors.grey[800],
          child: const Center(child: CircularProgressIndicator(color: Colors.red)),
        ),
        errorWidget: (context, url, error) => Container(
          width: 120,
          height: 180,
          color: Colors.grey[800],
          child: Icon(Icons.movie, color: Colors.grey[600], size: 50),
        ),
      );
    } else if (widget.imagePath != null && widget.imagePath!.isNotEmpty) {
      return Image.asset(
        widget.imagePath!,
        width: 120,
        height: 180,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: 120,
          height: 180,
          color: Colors.grey[800],
          child: Icon(Icons.movie, color: Colors.grey[600], size: 50),
        ),
      );
    } else {
      return Container(
        width: 120,
        height: 180,
        color: Colors.grey[800],
        child: Icon(Icons.movie, color: Colors.grey[600], size: 50),
      );
    }
  }
}
