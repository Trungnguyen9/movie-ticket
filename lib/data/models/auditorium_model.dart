class AuditoriumModel {
  final int id;
  final String name;
  final int? totalSeats;

  const AuditoriumModel({
    required this.id,
    required this.name,
    this.totalSeats,
  });

  factory AuditoriumModel.fromJson(Map<String, dynamic> json) {
    return AuditoriumModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      totalSeats: json['totalSeats'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (totalSeats != null) 'totalSeats': totalSeats,
    };
  }
}

