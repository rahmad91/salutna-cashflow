import 'package:uuid/uuid.dart';

class TransactionModel {
  final String id;
  final String userId;
  final double amount;
  final String description;
  final String type; // 'income' or 'expense'
  final String categoryId;
  final DateTime createdAt;

  const TransactionModel({
    required this.id,
    required this.userId,
    required this.amount,
    required this.description,
    required this.type,
    required this.categoryId,
    required this.createdAt,
  });

  bool get isIncome => type == 'income';

  TransactionModel copyWith({
    String? id,
    String? userId,
    double? amount,
    String? description,
    String? type,
    String? categoryId,
    DateTime? createdAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    final rawAmount = map['amount'];
    double parsedAmount = 0;
    if (rawAmount is int) {
      parsedAmount = rawAmount.toDouble();
    } else if (rawAmount is double) {
      parsedAmount = rawAmount;
    } else if (rawAmount is String) {
      parsedAmount = double.tryParse(rawAmount) ?? 0;
    }

    return TransactionModel(
      id: map['id']?.toString() ?? const Uuid().v4(),
      userId: map['user_id']?.toString() ?? '',
      amount: parsedAmount,
      description: map['description']?.toString().trim().isNotEmpty == true
          ? map['description'].toString()
          : 'Tanpa catatan',
      type: map['type']?.toString() ?? 'expense',
      categoryId: map['category_id']?.toString() ?? '',
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'amount': amount,
      'description': description,
      'type': type,
      'category_id': categoryId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
