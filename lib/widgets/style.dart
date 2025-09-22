import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/movie.dart';

class ProductCard extends StatelessWidget {
  final String? imagePath;
  final String? imageUrl;
  final String title;
  final Widget? destination;
  final Movie? movie;

  const ProductCard({
    Key? key,
    this.imagePath,
    this.imageUrl,
    required this.title,
    this.destination,
    this.movie,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (destination != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => destination!),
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
                        title,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (movie != null) ...[
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.star, color: Colors.amber, size: 16),
                            SizedBox(width: 4),
                            Text(
                              movie!.voteAverage.toStringAsFixed(1),
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Text(
                          movie!.releaseDate.isNotEmpty
                              ? movie!.releaseDate.substring(0, 4)
                              : 'Année inconnue',
                          style: TextStyle(color: Colors.white60, fontSize: 12),
                        ),
                      ],
                    ],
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
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: imageUrl!,
        width: 120,
        height: 180,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          width: 120,
          height: 180,
          color: Colors.grey[800],
          child: Center(child: CircularProgressIndicator(color: Colors.red)),
        ),
        errorWidget: (context, url, error) => Container(
          width: 120,
          height: 180,
          color: Colors.grey[800],
          child: Icon(Icons.movie, color: Colors.grey[600], size: 50),
        ),
      );
    } else if (imagePath != null && imagePath!.isNotEmpty) {
      return Image.asset(
        imagePath!,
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
