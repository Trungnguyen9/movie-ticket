import 'category_model.dart';

class MovieModel {
  final int? id;
  final String title;
  final String des;
  final String trailer;
  final int duration;
  final String poster;
  final String cast;
  final double avg;
  final String director;
  final String startDate;
  final String endDate;
  final CategoryModel? category;
  final GenreModel? genre;

  const MovieModel({
    this.id,
    required this.title,
    required this.des,
    required this.trailer,
    required this.duration,
    required this.poster,
    required this.cast,
    required this.avg,
    required this.director,
    required this.startDate,
    required this.endDate,
    this.category,
    this.genre,
  });

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    return MovieModel(
      id: json['id'] as int?,
      title: json['title'] as String? ?? '',
      des: json['des'] as String? ?? '',
      trailer: json['trailer'] as String? ?? '',
      duration: (json['duration'] as num?)?.toInt() ?? 0,
      poster: json['poster'] as String? ?? '',
      cast: json['cast'] as String? ?? '',
      avg: (json['avg'] as num?)?.toDouble() ?? 0.0,
      director: json['director'] as String? ?? '',
      startDate: json['startDate'] as String? ?? '',
      endDate: json['endDate'] as String? ?? '',
      category: json['category'] != null
          ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      genre: json['genre'] != null
          ? GenreModel.fromJson(json['genre'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'des': des,
      'trailer': trailer,
      'duration': duration,
      'poster': poster,
      'cast': cast,
      'avg': avg,
      'director': director,
      'startDate': startDate,
      'endDate': endDate,
      if (category != null) 'category': category!.toJson(),
      if (genre != null) 'genre': genre!.toJson(),
    };
  }
}

