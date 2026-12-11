class SeatTypeModel {
  final int id;
  final String name;
  final double price;
  final String? description;

  const SeatTypeModel({
    required this.id,
    required this.name,
    required this.price,
    this.description,
  });

  bool get isVip => id == 1 || name.toUpperCase().contains('VIP');

  factory SeatTypeModel.fromJson(Map<String, dynamic> json) {
    return SeatTypeModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Standard',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String?,
    );
  }
}

class SeatModel {
  final int id;
  final String row;
  final int col;
  final int state; // 0: Available, 1: Held by another user, 2: Held by me, 3: Sold
  final SeatTypeModel type;
  final double price;

  const SeatModel({
    required this.id,
    required this.row,
    required this.col,
    required this.state,
    required this.type,
    required this.price,
  });

  String get seatCode => '$row$col';
  bool get isHeldByOther => state == 1;
  bool get isHeldByMe => state == 2;
  bool get isSold => state == 3;
  bool get isBooked => isHeldByOther || isSold;
  bool get isAvailable => state == 0;
  bool get isVip => type.isVip;

  SeatModel copyWith({int? state}) {
    return SeatModel(
      id: id,
      row: row,
      col: col,
      state: state ?? this.state,
      type: type,
      price: price,
    );
  }

  factory SeatModel.fromJson(Map<String, dynamic> json) {
    return SeatModel(
      id: json['id'] as int? ?? 0,
      row: json['row'] as String? ?? '',
      col: json['col'] as int? ?? 0,
      state: json['state'] as int? ?? 0,
      type: json['type'] != null
          ? SeatTypeModel.fromJson(json['type'] as Map<String, dynamic>)
          : const SeatTypeModel(id: 0, name: 'Normal', price: 0),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

