import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:floutteur/screens/favorite.dart';
import 'package:floutteur/screens/product.dart';
import 'package:floutteur/widgets/movie_card.dart';
import 'package:floutteur/services/tmdb_service.dart';
import 'package:floutteur/models/movie.dart';
import 'package:floutteur/providers/auth_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Movie> popularMovies = [];
  List<Movie> nowPlayingMovies = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      // Charger les films populaires et en cours de diffusion en parallèle
      final results = await Future.wait([
        TMDBService.getPopularMovies(),
        TMDBService.getNowPlayingMovies(),
      ]);

      setState(() {
        popularMovies = results[0];
        nowPlayingMovies = results[1];
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monkey Body', style: TextStyle(fontSize: 40)),
        backgroundColor: const Color.fromARGB(98, 187, 48, 48),
        toolbarHeight: 50,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadMovies),
          Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              return PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'logout') {
                    _showLogoutDialog(context);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'logout',
                    child: Text('Se déconnecter'),
                  ),
                ],
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Text(
                    authProvider.user?.email.substring(0, 1).toUpperCase() ??
                        'U',
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              Text(
                'Monkey Body',
                style: TextStyle(
                  fontFamily: 'MONKEY',
                  fontSize: 70,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 20),

              if (isLoading)
                Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(color: Colors.red),
                  ),
                )
              else if (errorMessage != null)
                Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(Icons.error, color: Colors.red, size: 50),
                        SizedBox(height: 10),
                        Text(
                          'Erreur de chargement',
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                        SizedBox(height: 5),
                        Text(
                          errorMessage!,
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: _loadMovies,
                          child: Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                // Section Films Populaires
                if (popularMovies.isNotEmpty) ...[
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Films Populaires',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  ...popularMovies
                      .take(5)
                      .map(
                        (movie) => MovieCard(
                          imageUrl: movie.fullPosterUrl,
                          title: movie.title,
                          movie: movie,
                          destination: ProductScreen(movie: movie),
                        ),
                      ),
                ],

                SizedBox(height: 20),

                // Section Films en Cours
                if (nowPlayingMovies.isNotEmpty) ...[
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'En Cours de Diffusion',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  ...nowPlayingMovies
                      .take(5)
                      .map(
                        (movie) => MovieCard(
                          imageUrl: movie.fullPosterUrl,
                          title: movie.title,
                          movie: movie,
                          destination: ProductScreen(movie: movie),
                        ),
                      ),
                ],
              ],
            ],
          ),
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
              MaterialPageRoute(builder: (context) => HomeScreen()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => FavoriteScreen()),
            );
          }
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: 'favorite'),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Déconnexion', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Êtes-vous sûr de vouloir vous déconnecter ?',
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
            onPressed: () async {
              Navigator.pop(context);
              final authProvider = Provider.of<AuthProvider>(
                context,
                listen: false,
              );
              await authProvider.signOut();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              'Se déconnecter',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
