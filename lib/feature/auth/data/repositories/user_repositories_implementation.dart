
import 'package:stockly/core/constants/api_constants.dart';
import 'package:stockly/core/services/api_exception.dart';
import 'package:stockly/core/services/api_service.dart';
import 'package:stockly/core/services/storage_service.dart';
import 'package:stockly/feature/auth/data/model/user_model.dart';
import 'package:stockly/feature/auth/data/repositories/user_repositories.dart';

class UserRepositoriesImplementation extends UserRepository {
  final ApiService _api;
  final StorageService _storage;

  UserRepositoriesImplementation(this._api, this._storage);

  // Sign Up
  @override
  Future<UserModel> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final data = await _api.post(
      '${ApiConstants.authPath}/signup',
      body: {
        'email': email,
        'password': password,
        'data': {
          'full_name': fullName,
        },
      },
    );

    return _saveSession(data);
  }

  // Sign In
  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final data = await _api.post(
      '${ApiConstants.authPath}/token',
      query: {
        'grant_type': 'password',
      },
      body: {
        'email': email,
        'password': password,
      },
    );

    return _saveSession(data);
  }

  // Restore Session
  @override
  Future<UserModel?> restoreSession() async {
    final token = await _storage.getAccessToken();

    if (token == null) return null;

    try {
      return await _fetchUser();
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        final refreshed = await _refreshTokens();

        if (refreshed) {
          try {
            return await _fetchUser();
          } on ApiException {
            await _storage.clearTokens();
            return null;
          }
        }
      }

      await _storage.clearTokens();
      return null;
    }
  }

  // Sign Out
  @override
  Future<void> signOut() async {
    try {
      await _api.post(
        '${ApiConstants.authPath}/logout',
      );
    } catch (_) {
      // Continue clearing local session even if API fails.
    }

    await _storage.clearTokens();
  }

  // Fetch Current User
  Future<UserModel> _fetchUser() async {
    final data = await _api.get(
      '${ApiConstants.authPath}/user',
    );

    return UserModel.fromJson(
      data as Map<String, dynamic>,
    );
  }

  // Refresh Access Token
  Future<bool> _refreshTokens() async {
    final refreshToken = await _storage.getRefreshToken();

    if (refreshToken == null) return false;

    try {
      final data = await _api.post(
        '${ApiConstants.authPath}/token',
        query: {
          'grant_type': 'refresh_token',
        },
        body: {
          'refresh_token': refreshToken,
        },
      );

      await _saveSession(data);

      return true;
    } on ApiException {
      return false;
    }
  }

  // Save Session
  Future<UserModel> _saveSession(dynamic data) async {
    final json = data as Map<String, dynamic>;

    final accessToken = json['access_token'] as String?;
    final refreshToken = json['refresh_token'] as String?;

    if (accessToken == null || refreshToken == null) {
      throw const ApiException(
        'Account created. Please confirm your email, then log in.',
      );
    }

    await _storage.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    return UserModel.fromJson(
      json['user'] as Map<String, dynamic>,
    );
  }
}
