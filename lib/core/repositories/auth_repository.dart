import '../auth/auth_service.dart';
import '../constants/api_endpoints.dart';
import '../storage/hive_storage.dart';
import 'base_repository.dart';

class AuthRepository {
  final BaseRepository _repository;

  AuthRepository(this._repository);

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _repository.post(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
    );

    if (response.statusCode == 200) {
      final data = response.data as Map<String, dynamic>;

      if (data['token'] != null && data['user'] != null) {
        final user = UserModel.fromJson(data['user']);
        await HiveStorage.saveAuthToken(data['token']);
        await HiveStorage.saveTenantId(user.tenantId);
        await HiveStorage.saveTenantInfo(
          tenantId: user.tenantId,
          tenantName: user.tenantName,
          tenantLogo: user.avatar,
        );
        await HiveStorage.saveUserData(user.toJson());
        return user;
      }

      if (data['success'] == true) {
        final meResponse = await _repository.get(ApiEndpoints.me);
        if (meResponse.statusCode == 200) {
          final meData = meResponse.data as Map<String, dynamic>;
          final user = UserModel.fromJson(meData['user']);
          await HiveStorage.saveTenantId(user.tenantId);
          await HiveStorage.saveTenantInfo(
            tenantId: user.tenantId,
            tenantName: user.tenantName,
            tenantLogo: user.avatar,
          );
          await HiveStorage.saveUserData(user.toJson());
          return user;
        }
      }

      throw Exception('Login gagal');
    }

    throw Exception('Login gagal');
  }

  Future<UserModel?> getCurrentUser() async {
    try {
      final response = await _repository.get(ApiEndpoints.me);
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final userData = data['user'];
        if (userData == null) return null;
        final user = UserModel.fromJson(userData);
        await HiveStorage.saveUserData(user.toJson());
        return user;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> logout() async {
    try {
      await _repository.post(ApiEndpoints.logout);
    } catch (e) {
      // Ignore error
    } finally {
      await HiveStorage.clearAuth();
    }
  }

  Future<bool> isLoggedIn() async {
    final token = HiveStorage.getAuthToken();
    if (token == null || token.isEmpty) return false;
    return !HiveStorage.isTokenExpired();
  }
}
