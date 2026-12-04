import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:proyekakhir_app/data/local/database_helper.dart';
import 'package:proyekakhir_app/data/local/web_local_store.dart';
import 'package:proyekakhir_app/data/models/category_model.dart';
import 'package:proyekakhir_app/data/models/transaction_model.dart';
import 'package:uuid/uuid.dart';

class MonthlyStat {
  final String month;
  final double income;
  final double expense;

  const MonthlyStat({
    required this.month,
    required this.income,
    required this.expense,
  });
}

class CategoryStat {
  final String categoryId;
  final String categoryName;
  final double total;
  final double percentage;

  const CategoryStat({
    required this.categoryId,
    required this.categoryName,
    required this.total,
    required this.percentage,
  });
}

class TransactionRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final WebLocalStore _webStore = WebLocalStore.instance;

  Future<bool> get _useWebStore async {
    if (kIsWeb) return true;
    try {
      await _dbHelper.database;
      return false;
    } catch (_) {
      return true;
    }
  }

  Future<List<TransactionModel>> fetchTransactions(String userId) async {
    if (await _useWebStore) {
      final all = await _webStore.getTransactions();
      final list = all
          .where((row) => row['user_id'] == userId)
          .map((row) => TransactionModel.fromMap(row))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    }

    final db = await _dbHelper.database;
    final rows = await db.query(
      'transactions',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );

    return rows.map((row) => TransactionModel.fromMap(row)).toList();
  }

  Future<List<CategoryModel>> fetchCategories() async {
    if (await _useWebStore) {
      return WebLocalStore.defaultCategories
          .map((row) => CategoryModel.fromMap(row))
          .toList();
    }

    final db = await _dbHelper.database;
    final rows = await db.query('categories', orderBy: 'name ASC');
    return rows.map((row) => CategoryModel.fromMap(row)).toList();
  }

  Future<void> addTransaction({
    required String userId,
    required double amount,
    required String description,
    required String type,
    required String categoryId,
  }) async {
    final record = {
      'id': const Uuid().v4(),
      'user_id': userId,
      'amount': amount,
      'description': description,
      'type': type,
      'category_id': categoryId,
      'created_at': DateTime.now().toIso8601String(),
    };

    if (await _useWebStore) {
      final all = await _webStore.getTransactions();
      all.add(record);
      await _webStore.saveTransactions(all);
      return;
    }

    final db = await _dbHelper.database;
    await db.insert('transactions', record);
  }

  Future<void> updateTransaction({
    required String id,
    required double amount,
    required String description,
    required String type,
    required String categoryId,
  }) async {
    if (await _useWebStore) {
      final all = await _webStore.getTransactions();
      for (var i = 0; i < all.length; i++) {
        if (all[i]['id'] == id) {
          all[i]['amount'] = amount;
          all[i]['description'] = description;
          all[i]['type'] = type;
          all[i]['category_id'] = categoryId;
          break;
        }
      }
      await _webStore.saveTransactions(all);
      return;
    }

    final db = await _dbHelper.database;
    await db.update(
      'transactions',
      {
        'amount': amount,
        'description': description,
        'type': type,
        'category_id': categoryId,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteTransaction(String transactionId) async {
    if (await _useWebStore) {
      final all = await _webStore.getTransactions();
      all.removeWhere((row) => row['id'] == transactionId);
      await _webStore.saveTransactions(all);
      return;
    }

    final db = await _dbHelper.database;
    await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [transactionId],
    );
  }

  List<MonthlyStat> calculateMonthlyStats(List<TransactionModel> transactions) {
    final Map<String, double> monthlyIncome = {};
    final Map<String, double> monthlyExpense = {};
    final Set<String> allMonths = {};
    final formatter = DateFormat('MMM yyyy');

    for (final tx in transactions) {
      final month = formatter.format(tx.createdAt);
      allMonths.add(month);
      if (tx.type == 'income') {
        monthlyIncome[month] = (monthlyIncome[month] ?? 0) + tx.amount;
      } else {
        monthlyExpense[month] = (monthlyExpense[month] ?? 0) + tx.amount;
      }
    }

    final stats = allMonths
        .map((month) => MonthlyStat(
              month: month,
              income: monthlyIncome[month] ?? 0,
              expense: monthlyExpense[month] ?? 0,
            ))
        .toList();

    stats.sort((a, b) =>
        formatter.parse(a.month).compareTo(formatter.parse(b.month)));

    return stats;
  }

  List<CategoryStat> calculateCategoryBreakdown(
    List<TransactionModel> transactions,
    List<CategoryModel> categories, {
    String type = 'expense',
  }) {
    final categoryNames = {for (final c in categories) c.id: c.name};
    final Map<String, double> totals = {};
    double grandTotal = 0;

    for (final tx in transactions) {
      if (tx.type != type) continue;
      totals[tx.categoryId] = (totals[tx.categoryId] ?? 0) + tx.amount;
      grandTotal += tx.amount;
    }

    if (grandTotal == 0) return [];

    final result = totals.entries
        .map((e) => CategoryStat(
              categoryId: e.key,
              categoryName: categoryNames[e.key] ?? 'Lainnya',
              total: e.value,
              percentage: (e.value / grandTotal) * 100,
            ))
        .toList();

    result.sort((a, b) => b.total.compareTo(a.total));
    return result;
  }
}
