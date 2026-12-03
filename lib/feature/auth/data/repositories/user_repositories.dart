import '../model/user_model.dart';

abstract class UserRepository {
  Future<UserModel> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  Future<UserModel> signIn({
    required String email,
    required String password,
  });

  Future<UserModel?> restoreSession();

  Future<void> signOut();
}