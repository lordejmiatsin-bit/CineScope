class Movie {
  final int id;
  final String title;
  final String genre;
  final double rating;
  final int year;
  final String description;
  final double? kinopoiskRating;
  final String? posterUrl;

  const Movie({
    required this.id,
    required this.title,
    required this.genre,
    required this.rating,
    required this.year,
    required this.description,
    this.kinopoiskRating,
    this.posterUrl,
  });

  // Movie -> Map (բազայում պահելու համար)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'genre': genre,
      'rating': rating,
      'year': year,
      'description': description,
      'kinopoiskRating': kinopoiskRating,
      'posterUrl': posterUrl,
    };
  }

  // Map -> Movie (բազայից կարդալու համար)
  factory Movie.fromMap(Map<String, dynamic> map) {
    return Movie(
      id: map['id'] as int,
      title: map['title'] as String,
      genre: map['genre'] as String,
      rating: (map['rating'] as num).toDouble(),
      year: map['year'] as int,
      description: map['description'] as String,
      kinopoiskRating: (map['kinopoiskRating'] as num?)?.toDouble(),
      posterUrl: map['posterUrl'] as String?,
    );
  }
}