class MoviePost {
  final String id;
  final String userId;
  final String userName;
  final String movieTitle;
  final String reviewText;
  final double rating;
  final String? posterUrl;
  final String? userProfileUrl;
  final DateTime timestamp;

  MoviePost({
    required this.id,
    required this.userId,
    required this.userName,
    required this.movieTitle,
    required this.reviewText,
    required this.rating,
    required this.timestamp,
    this.posterUrl,
    this.userProfileUrl,
  });

  factory MoviePost.fromJson(Map<String, dynamic> json) {
    return MoviePost(
      id: json['id'],
      userId: json['user_id'],
      userName: json['user_name'],
      movieTitle: json['movie_title'],
      reviewText: json['review_text'],
      rating: (json['rating'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp']),
      posterUrl: json['poster_url'],
      userProfileUrl: json['user_profile_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'movie_title': movieTitle,
      'review_text': reviewText,
      'rating': rating,
    };
  }
}
