class User {
  final String id;
  final String name;
  final String email;
  final List<String> watchHistory;
  final List<String> favoriteGenres;
  final String? profileUrl;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.watchHistory = const [],
    this.favoriteGenres = const [],
    this.profileUrl,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      watchHistory: List<String>.from(json['watch_history'] ?? []),
      favoriteGenres: List<String>.from(json['favorite_genres'] ?? []),
      profileUrl: json['profile_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'watch_history': watchHistory,
      'favorite_genres': favoriteGenres,
      'profile_url': profileUrl,
    };
  }
}
