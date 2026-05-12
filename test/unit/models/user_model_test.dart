import 'package:flutter_test/flutter_test.dart';
import 'package:digileven_mobile/core/auth/auth_service.dart';

void main() {
  group('UserModel', () {
    test('should create UserModel from JSON', () {
      final json = {
        'id': 'user123',
        'name': 'John Doe',
        'email': 'john@example.com',
        'role': 'guru',
        'tenantId': 'tenant1',
        'tenantName': 'MA Al-Hikmah',
        'penugasan': ['guru-piket', 'wali-kelas'],
        'avatar': 'https://example.com/avatar.jpg',
      };

      final user = UserModel.fromJson(json);

      expect(user.id, 'user123');
      expect(user.name, 'John Doe');
      expect(user.email, 'john@example.com');
      expect(user.role, 'guru');
      expect(user.tenantId, 'tenant1');
      expect(user.tenantName, 'MA Al-Hikmah');
      expect(user.penugasan, ['guru-piket', 'wali-kelas']);
      expect(user.avatar, 'https://example.com/avatar.jpg');
    });

    test('should handle missing optional fields', () {
      final json = {
        'id': 'user123',
        'name': 'Jane Doe',
        'email': 'jane@example.com',
        'role': 'siswa',
        'tenantId': 'tenant1',
        'tenantName': 'MA Al-Hikmah',
      };

      final user = UserModel.fromJson(json);

      expect(user.penugasan, isEmpty);
      expect(user.avatar, isNull);
    });

    test('should handle alternative JSON keys', () {
      final json = {
        'id': 'user123',
        'nama': 'Ahmad Fauzi',
        'email': 'ahmad@example.com',
        'baseRole': 'guru',
        'tenant_id': 'tenant1',
        'tenant_name': 'MA Al-Hikmah',
      };

      final user = UserModel.fromJson(json);

      expect(user.name, 'Ahmad Fauzi');
      expect(user.role, 'guru');
      expect(user.tenantId, 'tenant1');
      expect(user.tenantName, 'MA Al-Hikmah');
    });

    test('should serialize to JSON', () {
      final user = UserModel(
        id: 'user123',
        name: 'John Doe',
        email: 'john@example.com',
        role: 'guru',
        tenantId: 'tenant1',
        tenantName: 'MA Al-Hikmah',
        penugasan: ['guru-piket'],
      );

      final json = user.toJson();

      expect(json['id'], 'user123');
      expect(json['name'], 'John Doe');
      expect(json['role'], 'guru');
      expect(json['penugasan'], ['guru-piket']);
    });

    test('isGuru should return true when role is guru', () {
      final user = UserModel(
        id: '1',
        name: 'Test',
        email: 'test@test.com',
        role: 'guru',
        tenantId: '1',
        tenantName: 'Test',
      );

      expect(user.isGuru, isTrue);
      expect(user.isSiswa, isFalse);
    });

    test('isSiswa should return true when role is siswa', () {
      final user = UserModel(
        id: '1',
        name: 'Test',
        email: 'test@test.com',
        role: 'siswa',
        tenantId: '1',
        tenantName: 'Test',
      );

      expect(user.isSiswa, isTrue);
      expect(user.isGuru, isFalse);
    });

    test('isGuruPiket should return true when penugasan contains guru-piket', () {
      final user = UserModel(
        id: '1',
        name: 'Test',
        email: 'test@test.com',
        role: 'guru',
        tenantId: '1',
        tenantName: 'Test',
        penugasan: ['guru-piket'],
      );

      expect(user.isGuruPiket, isTrue);
    });

    test('isWaliKelas should return true when penugasan contains wali-kelas', () {
      final user = UserModel(
        id: '1',
        name: 'Test',
        email: 'test@test.com',
        role: 'guru',
        tenantId: '1',
        tenantName: 'Test',
        penugasan: ['wali-kelas'],
      );

      expect(user.isWaliKelas, isTrue);
    });

    test('isGuruBK should return true when penugasan contains guru-bk', () {
      final user = UserModel(
        id: '1',
        name: 'Test',
        email: 'test@test.com',
        role: 'guru',
        tenantId: '1',
        tenantName: 'Test',
        penugasan: ['guru-bk'],
      );

      expect(user.isGuruBK, isTrue);
    });
  });
}
