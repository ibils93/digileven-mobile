import '../network/dio_client.dart';
import '../constants/api_endpoints.dart';
import '../storage/hive_storage.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String tenantId;
  final String tenantName;
  final String? taId;
  final List<String> penugasan;
  final String? avatar;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.tenantId,
    required this.tenantName,
    this.taId,
    this.penugasan = const [],
    this.avatar,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? json['nama'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? json['baseRole'] ?? '',
      tenantId: json['tenantId'] ?? json['tenant_id'] ?? '',
      tenantName: json['tenantName'] ?? json['tenant_name'] ?? '',
      taId: json['taId'] ?? json['ta_id'],
      penugasan: (json['penugasan'] as List?)?.map((e) => e.toString()).toList() ?? [],
      avatar: json['avatar'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'tenantId': tenantId,
      'tenantName': tenantName,
      'taId': taId,
      'penugasan': penugasan,
      'avatar': avatar,
    };
  }

  // Role checks
  bool get isGuru => role == 'guru';
  bool get isGuruPiket => penugasan.contains('guru-piket');
  bool get isWaliKelas => penugasan.contains('wali-kelas');
  bool get isGuruWali => penugasan.contains('guru-wali');
  bool get isGuruBK => penugasan.contains('guru-bk');
  bool get isKepala => penugasan.contains('kepala');
  bool get isSiswa => role == 'siswa';
  bool get isTendik => role == 'tendik';
}

class AuthService {
  final _dio = DioClient.instance;

  // Login
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        // Handle mobile token-based response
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

        // Handle web cookie-based response (success only)
        if (data['success'] == true) {
          // Fetch user data from /me endpoint
          final meResponse = await _dio.get(ApiEndpoints.me);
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
      } else {
        throw Exception('Login gagal');
      }
    } catch (e) {
      throw Exception('Login gagal: ${e.toString()}');
    }
  }

  // Get current user
  Future<UserModel?> getCurrentUser() async {
    try {
      final response = await _dio.get(ApiEndpoints.me);

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final userData = data['user'];
        if (userData == null) return null;
        final user = UserModel.fromJson(userData);

        // Update cached user data
        await HiveStorage.saveUserData(user.toJson());

        return user;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _dio.post(ApiEndpoints.logout);
    } catch (e) {
      // Ignore error
    } finally {
      await HiveStorage.clearAuth();
    }
  }

  // Check if logged in (token valid and not expired)
  Future<bool> isLoggedIn() async {
    final token = HiveStorage.getAuthToken();
    if (token == null || token.isEmpty) return false;
    return !HiveStorage.isTokenExpired();
  }
}
