import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/movie_model.dart';
import '../providers/movie_provider.dart';
import '../providers/theme_provider.dart';

class MovieDetailsScreen extends StatelessWidget {
  final Movie movie;
  const MovieDetailsScreen({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    // Dynamic theme colors
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final bgColor = isDark ? const Color(0xFF101010) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final primaryBurgundy = const Color(0xFF800000);
    final accentGold = const Color(0xFFC5A059);

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        slivers: [
          // Elegant animated header with movie poster
          SliverAppBar(
            expandedHeight: 450,
            pinned: true,
            backgroundColor: bgColor,
            iconTheme: IconThemeData(color: accentGold),
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                movie.posterPath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.broken_image),
              ),
            ),
          ),
          // Movie details content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    style: TextStyle(
                        color: textColor,
                        fontSize: 26,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  // Rating section
                  Row(
                    children: [
                      Icon(Icons.star, color: accentGold, size: 20),
                      const SizedBox(width: 5),
                      Text(
                        movie.rating.toString(),
                        style: TextStyle(color: textColor, fontSize: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Overview",
                    style: TextStyle(
                        color: accentGold,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    movie.overview,
                    style: TextStyle(
                        color: isDark ? Colors.white70 : Colors.black87,
                        fontSize: 16,
                        height: 1.5),
                  ),
                  const SizedBox(height: 30),

                  // Favorite Toggle Button
                  Consumer<MovieProvider>(
                    builder: (context, provider, child) {
                      bool isFav = provider.isFavorite(movie.id);
                      return SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                isFav ? Colors.red : primaryBurgundy,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            provider.toggleFavorite(movie.id);
                          },
                          icon: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: Colors.white,
                          ),
                          label: Text(
                            isFav
                                ? "REMOVE FROM FAVORITES"
                                : "ADD TO FAVORITES",
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
