class CastMember {
  final String name;
  final String role;
  final String? photoUrl;

  const CastMember({
    required this.name,
    required this.role,
    this.photoUrl,
  });

  Map<String, dynamic> toMap() => {
    'name': name,
    'role': role,
    'photoUrl': photoUrl,
  };

  factory CastMember.fromMap(Map<String, dynamic> map) {
    return CastMember(
      name: map['name'] as String,
      role: (map['role'] as String?) ?? '',
      photoUrl: map['photoUrl'] as String?,
    );
  }
}

class Movie {
  final int id;
  final String title;
  final String genre;
  final double rating;
  final int year;
  final String description;
  final String director;
  final String duration;
  final double? kinopoiskRating;
  final String? posterUrl;
  final String? trailerUrl;
  final List<CastMember> cast;

  const Movie({
    required this.id,
    required this.title,
    required this.genre,
    required this.rating,
    required this.year,
    required this.description,
    this.director = '',
    this.duration = '',
    this.kinopoiskRating,
    this.posterUrl,
    this.trailerUrl,
    this.cast = const [],
  });

  Movie copyWith({
    int? id,
    String? title,
    String? genre,
    double? rating,
    int? year,
    String? description,
    String? director,
    String? duration,
    double? kinopoiskRating,
    String? posterUrl,
    String? trailerUrl,
    List<CastMember>? cast,
  }) {
    return Movie(
      id: id ?? this.id,
      title: title ?? this.title,
      genre: genre ?? this.genre,
      rating: rating ?? this.rating,
      year: year ?? this.year,
      description: description ?? this.description,
      director: director ?? this.director,
      duration: duration ?? this.duration,
      kinopoiskRating: kinopoiskRating ?? this.kinopoiskRating,
      posterUrl: posterUrl ?? this.posterUrl,
      trailerUrl: trailerUrl ?? this.trailerUrl,
      cast: cast ?? this.cast,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'genre': genre,
      'rating': rating,
      'year': year,
      'description': description,
      'director': director,
      'duration': duration,
      'kinopoiskRating': kinopoiskRating,
      'posterUrl': posterUrl,
      'trailerUrl': trailerUrl,
      'cast': cast.map((c) => c.toMap()).toList(),
    };
  }

  factory Movie.fromMap(Map<String, dynamic> map) {
    final rawCast = map['cast'];
    List<CastMember> parsedCast = [];
    if (rawCast is List) {
      for (final item in rawCast) {
        if (item is Map<String, dynamic>) {
          parsedCast.add(CastMember.fromMap(item));
        } else if (item is String && item.trim().isNotEmpty) {
          parsedCast.add(CastMember(name: item.trim(), role: 'Դերասան'));
        }
      }
    }

    return Movie(
      id: map['id'] as int,
      title: map['title'] as String,
      genre: map['genre'] as String,
      rating: (map['rating'] as num).toDouble(),
      year: map['year'] as int,
      description: map['description'] as String,
      director: (map['director'] as String?) ?? '',
      duration: (map['duration'] as String?) ?? '',
      kinopoiskRating: (map['kinopoiskRating'] as num?)?.toDouble(),
      posterUrl: map['posterUrl'] as String?,
      trailerUrl: map['trailerUrl'] as String?,
      cast: parsedCast,
    );
  }
}