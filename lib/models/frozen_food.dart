class FrozenFood {
  final String? id;
  final String userId;
  final String name;
  final String category;
  final int stock;
  final double price;
  final String? notes;
  final DateTime? createdAt;

  FrozenFood({
    this.id,
    required this.userId,
    required this.name,
    required this.category,
    required this.stock,
    required this.price,
    this.notes,
    this.createdAt,
  });

  factory FrozenFood.fromJson(Map<String, dynamic> json) {
    return FrozenFood(
      id: json['id']?.toString(),
      userId: json['user_id'] ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      stock: json['stock'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
      notes: json['notes'],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'name': name,
        'category': category,
        'stock': stock,
        'price': price,
        'notes': notes,
      };

  FrozenFood copyWith({
    String? id,
    String? userId,
    String? name,
    String? category,
    int? stock,
    double? price,
    String? notes,
  }) {
    return FrozenFood(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      category: category ?? this.category,
      stock: stock ?? this.stock,
      price: price ?? this.price,
      notes: notes ?? this.notes,
      createdAt: createdAt,
    );
  }

  static const List<String> categories = [
    'Daging & Unggas',
    'Seafood',
    'Sayuran',
    'Makanan Siap Saji',
    'Dessert & Es Krim',
    'Dimsum & Snack',
    'Lainnya',
  ];
}