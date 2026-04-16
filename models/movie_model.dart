class Movie {
  final String id;
  final String title;
  final String overview;
  final String posterPath;
  final double rating;

  Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.rating,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    String path = json['poster_path'] ?? '';
    String fullImageUrl;

    if (path.isEmpty) {
      fullImageUrl = 'https://via.placeholder.com/500x750?text=No+Image';
    } else if (path.startsWith('http')) {
      fullImageUrl = path;
    } else {
      fullImageUrl = 'https://image.tmdb.org/t/p/w500$path';
    }

    return Movie(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? json['original_title'] ?? 'No Title',
      overview: json['overview'] ?? 'No Description',
      posterPath: fullImageUrl,
      rating: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
    );
  }
}