import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/storage/hive_storage.dart';
import '../../core/network/dio_client.dart';

class SyncProvider extends ChangeNotifier {
  bool _isOnline = true;
  int _pendingCount = 0;
  bool _isSyncing = false;

  bool get isOnline => _isOnline;
  int get pendingCount => _pendingCount;
  bool get isSyncing => _isSyncing;

  void setConnectivity(bool isOnline) {
    _isOnline = isOnline;
    notifyListeners();
  }

  void updatePendingCount(int count) {
    _pendingCount = count;
    notifyListeners();
  }

  Future<void> syncAll() async {
    if (!_isOnline || _isSyncing) return;

    _isSyncing = true;
    notifyListeners();

    final pendingItems = HiveStorage.getPendingSyncs();
    int successCount = 0;
    int failCount = 0;

    for (int i = 0; i < pendingItems.length; i++) {
      final item = pendingItems[i];
      final endpoint = item['endpoint'] as String?;
      final method = item['method'] as String? ?? 'POST';
      final data = item['data'] as Map<String, dynamic>?;

      if (endpoint == null) continue;

      try {
        if (method == 'POST') {
          await DioClient.instance.post(endpoint, data: data);
        } else if (method == 'PATCH') {
          await DioClient.instance.patch(endpoint, data: data);
        } else if (method == 'PUT') {
          await DioClient.instance.put(endpoint, data: data);
        }
        successCount++;
      } catch (e) {
        failCount++;
      }
    }

    if (successCount > 0) {
      await HiveStorage.clearPendingSyncs();
    }

    _pendingCount = HiveStorage.getPendingSyncCount();
    _isSyncing = false;
    notifyListeners();
  }

  Future<void> addToSyncQueue({
    required String endpoint,
    String method = 'POST',
    Map<String, dynamic>? data,
  }) async {
    await HiveStorage.addPendingSync({
      'endpoint': endpoint,
      'method': method,
      'data': data,
      'timestamp': DateTime.now().toIso8601String(),
    });
    _pendingCount = HiveStorage.getPendingSyncCount();
    notifyListeners();

    if (_isOnline) {
      await syncAll();
    }
  }
}

final syncProvider = ChangeNotifierProvider<SyncProvider>((ref) {
  return SyncProvider();
});
