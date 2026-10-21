import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';

class FakeFlutterSecureStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> _data = {};

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _data[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value != null) {
      _data[key] = value;
    } else {
      _data.remove(key);
    }
  }

  @override
  Future<void> delete({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _data.remove(key);
  }

  @override
  Future<void> deleteAll({
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _data.clear();
  }
}

void main() {
  group('SecureSessionManager', () {
    late FakeFlutterSecureStorage fakeStorage;
    late SecureSessionManager manager;

    setUp(() {
      fakeStorage = FakeFlutterSecureStorage();
      manager = SecureSessionManager(storage: fakeStorage);
    });

    test('initial state has no session or tokens', () async {
      expect(await manager.getSession(), isNull);
      expect(await manager.getAccessToken(), isNull);
      expect(await manager.getRefreshToken(), isNull);
    });

    test('saveSession securely writes session payload and distinct token keys', () async {
      final session = UserSession(
        userId: 'usr-secure-123',
        phoneNumber: '+998901234567',
        accessToken: 'access-jwt-abc',
        refreshToken: 'refresh-token-xyz',
        expiresAt: DateTime(2026, 10, 21, 15, 0),
        roles: const ['FARMER', 'SELLER'],
      );

      await manager.saveSession(session);

      expect(await manager.getAccessToken(), equals('access-jwt-abc'));
      expect(await manager.getRefreshToken(), equals('refresh-token-xyz'));

      final restored = await manager.getSession();
      expect(restored, isNotNull);
      expect(restored!.userId, equals('usr-secure-123'));
      expect(restored.phoneNumber, equals('+998901234567'));
      expect(restored.accessToken, equals('access-jwt-abc'));
      expect(restored.refreshToken, equals('refresh-token-xyz'));
      expect(restored.roles, equals(['FARMER', 'SELLER']));
    });

    test('clearSession removes all stored keys', () async {
      final session = UserSession(
        userId: 'usr-secure-123',
        phoneNumber: '+998901234567',
        accessToken: 'access-jwt-abc',
        refreshToken: 'refresh-token-xyz',
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
      );

      await manager.saveSession(session);
      expect(await manager.getSession(), isNotNull);

      await manager.clearSession();
      expect(await manager.getSession(), isNull);
      expect(await manager.getAccessToken(), isNull);
      expect(await manager.getRefreshToken(), isNull);
    });

    test('corrupted session payload clears storage and returns null safely', () async {
      await fakeStorage.write(key: 'hosil_user_session', value: 'not-valid-json{{{{');
      await fakeStorage.write(key: 'hosil_access_token', value: 'stale-token');

      final session = await manager.getSession();
      expect(session, isNull);
      expect(await manager.getAccessToken(), isNull);
    });
  });
}
