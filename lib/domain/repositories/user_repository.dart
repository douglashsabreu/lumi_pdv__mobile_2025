import '../models/user.dart';

abstract class UserRepository {
  Future<User?> getByEmail(String email);
  Future<User?> getById(String id);
  Future<void> save(User user);
  Future<bool> validateCredentials(String email, String password);
}

