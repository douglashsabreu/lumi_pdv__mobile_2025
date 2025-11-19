import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/models/user.dart';
import '../../domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  static const String _boxName = 'users';

  Future<Box> get _box async => await Hive.openBox(_boxName);

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  @override
  Future<User?> getByEmail(String email) async {
    final box = await _box;
    final users = box.values.toList();
    try {
      final userMap = users.firstWhere(
        (u) => (u as Map)['email'] == email,
      ) as Map<dynamic, dynamic>;
      return User.fromMap(Map<String, dynamic>.from(userMap));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<User?> getById(String id) async {
    final box = await _box;
    final map = box.get(id) as Map<dynamic, dynamic>?;
    if (map == null) return null;
    return User.fromMap(Map<String, dynamic>.from(map));
  }

  @override
  Future<void> save(User user) async {
    final box = await _box;
    await box.put(user.id, user.toMap());
  }

  @override
  Future<bool> validateCredentials(String email, String password) async {
    final user = await getByEmail(email);
    if (user == null) return false;
    final passwordHash = _hashPassword(password);
    return user.passwordHash == passwordHash;
  }
}

