class GhibliFilm {
  final String id;
  final String title;
  final String description;
  final String director;
  final String releaseDate;
  final String banner;
  final String? rtScore;

  GhibliFilm({
    required this.id,
    required this.title,
    required this.description,
    required this.director,
    required this.releaseDate,
    required this.banner,
    this.rtScore,
  });

  factory GhibliFilm.fromJson(Map<String, dynamic> json) {
    return GhibliFilm(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      director: json['director'],
      releaseDate: json['release_date'],
      banner: json['movie_banner'] ?? '',
      rtScore: json['rt_score']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'director': director,
        'release_date': releaseDate,
        'movie_banner': banner,
        'rt_score': rtScore,
      };
}