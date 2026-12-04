import 'package:flutter/foundation.dart';
import 'package:proyekakhir_app/data/local/database_helper.dart';
import 'package:proyekakhir_app/data/local/web_local_store.dart';
import 'package:proyekakhir_app/data/models/local_user.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

class LocalAuthRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final WebLocalStore _webStore = WebLocalStore.instance;
  static const String _sessionKey = 'current_user_id';

  Future<bool> get _useWebStore async {
    if (kIsWeb) return true;
    try {
      await _dbHelper.database;
      return false;
    } catch (_) {
      return true;
    }
  }

  Future<LocalUser?> getCurrentUser() async {
    if (await _useWebStore) {
      final userId = await _webStore.getCurrentUserId();
      if (userId == null || userId.isEmpty) return null;
      final users = await _webStore.getUsers();
      for (final u in users) {
        if (u['id'] == userId) return LocalUser.fromMap(u);
      }
      return null;
    }

    final db = await _dbHelper.database;
    final sessionRows = await db.query(
      'session',
      where: 'key = ?',
      whereArgs: [_sessionKey],
      limit: 1,
    );
    if (sessionRows.isEmpty) return null;

    final userId = sessionRows.first['value']?.toString();
    if (userId == null || userId.isEmpty) return null;

    final userRows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (userRows.isEmpty) return null;

    return LocalUser.fromMap(userRows.first);
  }

  Future<LocalUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final userId = const Uuid().v4();

    if (await _useWebStore) {
      final users = await _webStore.getUsers();
      if (users.any((u) => u['email'] == normalizedEmail)) {
        throw Exception('Email sudah terdaftar. Silakan masuk.');
      }
      users.add({
        'id': userId,
        'name': name.trim(),
        'email': normalizedEmail,
        'password': password,
        'avatar_path': null,
        'created_at': DateTime.now().toIso8601String(),
      });
      await _webStore.saveUsers(users);
      return LocalUser(id: userId, name: name.trim(), email: normalizedEmail);
    }

    final db = await _dbHelper.database;
    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      throw Exception('Email sudah terdaftar. Silakan masuk.');
    }

    await db.insert('users', {
      'id': userId,
      'name': name.trim(),
      'email': normalizedEmail,
      'password': password,
      'avatar_path': null,
      'created_at': DateTime.now().toIso8601String(),
    });

    return LocalUser(
      id: userId,
      name: name.trim(),
      email: normalizedEmail,
    );
  }

  Future<LocalUser> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (await _useWebStore) {
      final users = await _webStore.getUsers();
      for (final u in users) {
        if (u['email'] == normalizedEmail && u['password'] == password) {
          final user = LocalUser.fromMap(u);
          await _webStore.setCurrentUserId(user.id);
          return user;
        }
      }
      throw Exception('Email atau kata sandi salah.');
    }

    final db = await _dbHelper.database;
    final rows = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [normalizedEmail, password],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw Exception('Email atau kata sandi salah.');
    }

    final user = LocalUser.fromMap(rows.first);
    await db.insert(
      'session',
      {'key': _sessionKey, 'value': user.id},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return user;
  }

  Future<void> signOut() async {
    if (await _useWebStore) {
      await _webStore.setCurrentUserId(null);
      return;
    }

    final db = await _dbHelper.database;
    await db.delete(
      'session',
      where: 'key = ?',
      whereArgs: [_sessionKey],
    );
  }

  Future<LocalUser?> updateProfile({
    required String userId,
    String? name,
    String? avatarPath,
  }) async {
    if (await _useWebStore) {
      final users = await _webStore.getUsers();
      for (var i = 0; i < users.length; i++) {
        if (users[i]['id'] == userId) {
          if (name != null) users[i]['name'] = name.trim();
          if (avatarPath != null) users[i]['avatar_path'] = avatarPath;
          await _webStore.saveUsers(users);
          return LocalUser.fromMap(users[i]);
        }
      }
      return null;
    }

    final db = await _dbHelper.database;
    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name.trim();
    if (avatarPath != null) updates['avatar_path'] = avatarPath;

    if (updates.isNotEmpty) {
      await db.update(
        'users',
        updates,
        where: 'id = ?',
        whereArgs: [userId],
      );
    }

    return getCurrentUser();
  }
}
