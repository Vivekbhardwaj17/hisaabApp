class ExpenseModel {
  final int? id;
  final double amount;
  final String category;
  final String paymentMethod;
  final String description;
  final String notes;
  final DateTime expenseDate;
  final DateTime createdAt;
  final double? lat;
  final double? lng;

  const ExpenseModel({
    this.id,
    required this.amount,
    required this.category,
    required this.paymentMethod,
    this.description = '',
    this.notes = '',
    required this.expenseDate,
    required this.createdAt,
    this.lat,
    this.lng,
  });

  bool get hasLocation => lat != null && lng != null;

  ExpenseModel copyWith({
    int? id,
    double? amount,
    String? category,
    String? paymentMethod,
    String? description,
    String? notes,
    DateTime? expenseDate,
    DateTime? createdAt,
    double? lat,
    double? lng,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      expenseDate: expenseDate ?? this.expenseDate,
      createdAt: createdAt ?? this.createdAt,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'category': category,
      'paymentMethod': paymentMethod,
      'description': description,
      'notes': notes,
      'expenseDate': expenseDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'lat': lat,
      'lng': lng,
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'] as int?,
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      paymentMethod: map['paymentMethod'] as String,
      description: map['description'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
      expenseDate: DateTime.parse(map['expenseDate'] as String),
      createdAt: DateTime.parse(map['createdAt'] as String),
      lat: map['lat'] as double?,
      lng: map['lng'] as double?,
    );
  }
}
