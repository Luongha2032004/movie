class Movie {
  final int id;
  final String title;
  final String backDropPath;
  final String overview;
  final double voteAverage;
  final String releaseDate;
  final String posterPath;

  Movie({
    required this.id,
    required this.title,
    required this.backDropPath,
    required this.overview,
    required this.voteAverage,
    required this.releaseDate,
    required this.posterPath,
  });

  factory Movie.fromMap(Map<String, dynamic> json) {
    return Movie(
      id: json['id'],
      title: json['title'] ?? '',
      backDropPath: json['backdrop_path'] ?? '',
      overview: json['overview'] ?? '',
      voteAverage: (json['vote_average'] ?? 0).toDouble(),
      releaseDate: json['release_date'] ?? '',
      posterPath: json['poster_path'] ?? '',
    );
  }
}
