// lib/models/user.dart
class User {
  final String id;
  final String username;
  final String email;
  final String role;
  final String profilePicture;
  final List<String> watchlist;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    required this.profilePicture,
    required this.watchlist,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? json['id'],
      username: json['username'],
      email: json['email'],
      role: json['role'],
      profilePicture: json['profilePicture'],
      watchlist: List<String>.from(json['watchlist'] ?? []),
    );
  }
}

// lib/models/movie.dart
class Movie {
  final String id;
  final String title;
  final String description;
  final List<String> genre;
  final int releaseYear;
  final String director;
  final List<String> cast;
  final int duration;
  final String poster;
  final String? trailer;
  final double averageRating;
  final int totalReviews;
  final DateTime createdAt;

  Movie({
    required this.id,
    required this.title,
    required this.description,
    required this.genre,
    required this.releaseYear,
    required this.director,
    required this.cast,
    required this.duration,
    required this.poster,
    this.trailer,
    required this.averageRating,
    required this.totalReviews,
    required this.createdAt,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['_id'] ?? json['id'],
      title: json['title'],
      description: json['description'],
      genre: List<String>.from(json['genre']),
      releaseYear: json['releaseYear'],
      director: json['director'],
      cast: List<String>.from(json['cast']),
      duration: json['duration'],
      poster: json['poster'],
      trailer: json['trailer'],
      averageRating: (json['averageRating'] ?? 0).toDouble(),
      totalReviews: json['totalReviews'] ?? 0,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  String get genreString => genre.join(', ');

  String get durationString {
    final hours = duration ~/ 60;
    final minutes = duration % 60;
    return hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m';
  }
}

// lib/models/review.dart
class Review {
  final String id;
  final String movieId;
  final ReviewUser user;
  final int rating;
  final String comment;
  final List<String> likes;
  final List<String> dislikes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Review({
    required this.id,
    required this.movieId,
    required this.user,
    required this.rating,
    required this.comment,
    required this.likes,
    required this.dislikes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['_id'] ?? json['id'],
      movieId: json['movie'],
      user: ReviewUser.fromJson(json['user']),
      rating: json['rating'],
      comment: json['comment'],
      likes: List<String>.from(json['likes'] ?? []),
      dislikes: List<String>.from(json['dislikes'] ?? []),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  int get likeCount => likes.length;
  int get dislikeCount => dislikes.length;
}

class ReviewUser {
  final String id;
  final String username;
  final String profilePicture;

  ReviewUser({
    required this.id,
    required this.username,
    required this.profilePicture,
  });

  factory ReviewUser.fromJson(Map<String, dynamic> json) {
    return ReviewUser(
      id: json['_id'] ?? json['id'],
      username: json['username'],
      profilePicture: json['profilePicture'],
    );
  }
}
