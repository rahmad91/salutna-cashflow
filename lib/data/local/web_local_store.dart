import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Cross-platform JSON local storage backed by SharedPreferences (used on Web
/// or as a fallback when SQLite is unavailable).
class WebLocalStore {
  WebLocalStore._();
  static final WebLocalStore instance = WebLocalStore._();

  static const String _usersKey = 'salutna_users';
  static const String _txKey = 'salutna_transactions';
  static const String _sessionKey = 'salutna_current_user_id';

  static const List<Map<String, String>> defaultCategories = [
    {'id': 'cat_food', 'name': 'Makanan & Minuman'},
    {'id': 'cat_transport', 'name': 'Transportasi'},
    {'id': 'cat_shopping', 'name': 'Belanja'},
    {'id': 'cat_bills', 'name': 'Tagihan & Utilitas'},
    {'id': 'cat_entertainment', 'name': 'Hiburan'},
    {'id': 'cat_health', 'name': 'Kesehatan'},
    {'id': 'cat_salary', 'name': 'Gaji'},
    {'id': 'cat_bonus', 'name': 'Bonus & Hadiah'},
    {'id': 'cat_invest', 'name': 'Investasi'},
    {'id': 'cat_other', 'name': 'Lainnya'},
  ];

  Future<List<Map<String, dynamic>>> getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List;
    return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> saveUsers(List<Map<String, dynamic>> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  Future<String?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_sessionKey);
  }

  Future<void> setCurrentUserId(String? userId) async {
    final prefs = await SharedPreferences.getInstance();
    if (userId == null) {
      await prefs.remove(_sessionKey);
    } else {
      await prefs.setString(_sessionKey, userId);
    }
  }

  Future<List<Map<String, dynamic>>> getTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_txKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List;
    return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> saveTransactions(List<Map<String, dynamic>> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_txKey, jsonEncode(transactions));
  }
}
