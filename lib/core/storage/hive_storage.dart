import 'package:hive/hive.dart';

class HiveStorage {
  static const String _authBoxName = 'auth';
  static const String _dataBoxName = 'data';
  static const String _syncBoxName = 'sync';

  static late Box _authBox;
  static late Box _dataBox;
  static late Box _syncBox;

  static Future<void> init() async {
    _authBox = await Hive.openBox(_authBoxName);
    _dataBox = await Hive.openBox(_dataBoxName);
    _syncBox = await Hive.openBox(_syncBoxName);
  }

  // Auth Storage
  static Future<void> saveAuthToken(String token) async {
    await _authBox.put('auth_token', token);
    await _authBox.put('token_expiry', DateTime.now().add(const Duration(hours: 12)).toIso8601String());
  }

  static String? getAuthToken() {
    return _authBox.get('auth_token') as String?;
  }

  static bool isTokenExpired() {
    final expiryStr = _authBox.get('token_expiry') as String?;
    if (expiryStr == null) return true;
    final expiry = DateTime.tryParse(expiryStr);
    if (expiry == null) return true;
    return DateTime.now().isAfter(expiry);
  }

  static Future<void> saveTenantId(String tenantId) async {
    await _authBox.put('tenant_id', tenantId);
  }

  static String? getTenantId() {
    return _authBox.get('tenant_id') as String?;
  }

  // Tenant Info (persistent, not cleared on logout)
  static Future<void> saveTenantInfo({
    required String tenantId,
    required String tenantName,
    String? tenantLogo,
  }) async {
    await _authBox.put('tenant_info', {
      'tenantId': tenantId,
      'tenantName': tenantName,
      'tenantLogo': tenantLogo ?? '',
    });
  }

  static Map<String, dynamic>? getTenantInfo() {
    return _authBox.get('tenant_info') as Map<String, dynamic>?;
  }

  static Future<void> clearTenantInfo() async {
    await _authBox.delete('tenant_info');
  }

  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    await _authBox.put('user_data', userData);
  }

  static Map<String, dynamic>? getUserData() {
    return _authBox.get('user_data') as Map<String, dynamic>?;
  }

  // Clear auth but keep tenant info
  static Future<void> clearAuth() async {
    await _authBox.delete('auth_token');
    await _authBox.delete('token_expiry');
    await _authBox.delete('user_data');
    // Keep tenant_id and tenant_info for public home display
  }

  // Clear everything (for reinstall/reset)
  static Future<void> clearAll() async {
    await _authBox.clear();
    await _dataBox.clear();
    await _syncBox.clear();
  }

  // Data Storage (cached data)
  static Future<void> saveCachedData(String key, dynamic value) async {
    await _dataBox.put(key, value);
  }

  static T? getCachedData<T>(String key) {
    return _dataBox.get(key) as T?;
  }

  static Future<void> clearCachedData() async {
    await _dataBox.clear();
  }

  // Sync Queue (offline pending operations)
  static Future<void> addPendingSync(Map<String, dynamic> syncData) async {
    final syncList = _syncBox.get('pending_sync', defaultValue: []) as List;
    syncList.add(syncData);
    await _syncBox.put('pending_sync', syncList);
  }

  static List<Map<String, dynamic>> getPendingSyncs() {
    final syncList = _syncBox.get('pending_sync', defaultValue: []) as List;
    return syncList.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  static Future<void> removePendingSync(int index) async {
    final syncList = _syncBox.get('pending_sync', defaultValue: []) as List;
    syncList.removeAt(index);
    await _syncBox.put('pending_sync', syncList);
  }

  static Future<void> clearPendingSyncs() async {
    await _syncBox.delete('pending_sync');
  }

  static int getPendingSyncCount() {
    final syncList = _syncBox.get('pending_sync', defaultValue: []) as List;
    return syncList.length;
  }
}
