class CastMember {
  final String name;
  final String character;
  final String profileUrl;

  CastMember({
    required this.name,
    required this.character,
    required this.profileUrl,
  });

  factory CastMember.fromJson(Map<String, dynamic> json) {
    return CastMember(
      name: json['name'] ?? '',
      character: json['character'] ?? '',
      profileUrl: json['profileUrl'] ?? '',
    );
  }
}

class Movie {
  final String id;
  final String title;
  final String posterUrl;
  final String backdropUrl;
  final double rating;
  final List<String> genres;
  final int releaseYear;
  final int runtimeMinutes;
  final String synopsis;
  final List<CastMember> cast;

  Movie({
    required this.id,
    required this.title,
    required this.posterUrl,
    required this.backdropUrl,
    required this.rating,
    required this.genres,
    required this.releaseYear,
    required this.runtimeMinutes,
    required this.synopsis,
    required this.cast,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      posterUrl: json['posterUrl'] ?? '',
      backdropUrl: json['backdropUrl'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      genres: List<String>.from(json['genres'] ?? []),
      releaseYear: json['releaseYear'] ?? 0,
      runtimeMinutes: json['runtimeMinutes'] ?? 0,
      synopsis: json['synopsis'] ?? '',
      cast: (json['cast'] as List?)
              ?.map((c) => CastMember.fromJson(c))
              .toList() ??
          [],
    );
  }
}
