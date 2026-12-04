import 'package:proyekakhir_app/data/models/category_model.dart';
import 'package:proyekakhir_app/data/models/transaction_model.dart';
import 'package:proyekakhir_app/data/repositories/transaction_repository.dart';

abstract class TransactionState {}

class TransactionInitial extends TransactionState {}

class TransactionLoading extends TransactionState {}

class TransactionLoaded extends TransactionState {
  final List<TransactionModel> transactions;
  final List<CategoryModel> categories;
  final List<MonthlyStat> monthlyStats;
  final bool isSubmitting;
  final String? actionMessage;

  TransactionLoaded({
    required this.transactions,
    this.categories = const [],
    this.monthlyStats = const [],
    this.isSubmitting = false,
    this.actionMessage,
  });

  double get totalIncome => transactions
      .where((t) => t.type == 'income')
      .fold(0, (sum, t) => sum + t.amount);

  double get totalExpense => transactions
      .where((t) => t.type != 'income')
      .fold(0, (sum, t) => sum + t.amount);

  double get totalBalance => totalIncome - totalExpense;

  String categoryName(String categoryId) {
    for (final c in categories) {
      if (c.id == categoryId) return c.name;
    }
    return 'Lainnya';
  }

  TransactionLoaded copyWith({
    List<TransactionModel>? transactions,
    List<CategoryModel>? categories,
    List<MonthlyStat>? monthlyStats,
    bool? isSubmitting,
    String? actionMessage,
  }) {
    return TransactionLoaded(
      transactions: transactions ?? this.transactions,
      categories: categories ?? this.categories,
      monthlyStats: monthlyStats ?? this.monthlyStats,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      actionMessage: actionMessage,
    );
  }
}

class TransactionError extends TransactionState {
  final String message;

  TransactionError(this.message);
}
