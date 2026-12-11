class RevenueModel {
  final String date;
  final double total;

  const RevenueModel({
    required this.date,
    required this.total,
  });

  factory RevenueModel.fromJson(Map<String, dynamic> json) {
    return RevenueModel(
      date: json['date'] as String? ?? '',
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

