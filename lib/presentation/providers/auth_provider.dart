import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/user.dart';
import '../../domain/repositories/user_repository.dart';
import 'repositories_provider.dart';

final authProvider = StateNotifierProvider<AuthNotifier, User?>((ref) {
  return AuthNotifier(ref.read(userRepositoryProvider));
});

class AuthNotifier extends StateNotifier<User?> {
  final UserRepository _userRepository;

  AuthNotifier(this._userRepository) : super(null);

  Future<bool> login(String email, String password) async {
    final isValid = await _userRepository.validateCredentials(email, password);
    if (isValid) {
      final user = await _userRepository.getByEmail(email);
      state = user;
      return true;
    }
    return false;
  }

  Future<bool> register(String email, String name, String password) async {
    final existingUser = await _userRepository.getByEmail(email);
    if (existingUser != null) {
      return false;
    }

    final user = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      email: email,
      name: name,
      passwordHash: _hashPassword(password),
    );

    await _userRepository.save(user);
    state = user;
    return true;
  }

  void logout() {
    state = null;
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}

