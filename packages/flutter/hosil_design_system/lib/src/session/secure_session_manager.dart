import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';

/// Secure session manager backed by platform keychain / keystore.
/// Enforces encrypted storage on Android via Android Keystore + EncryptedSharedPreferences (AES-256 GCM).
/// Prevents storage of plaintext tokens or unencrypted SharedPreferences for production compliance.
class SecureSessionManager implements SessionManagerPort {
  static const String _keySession = 'hosil_user_session';
  static const String _keyAccessToken = 'hosil_access_token';
  static const String _keyRefreshToken = 'hosil_refresh_token';

  final FlutterSecureStorage _storage;

  SecureSessionManager({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
                resetOnError: true,
              ),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock,
              ),
            );

  @override
  Future<String?> getAccessToken() async {
    return _storage.read(key: _keyAccessToken);
  }

  @override
  Future<String?> getRefreshToken() async {
    return _storage.read(key: _keyRefreshToken);
  }

  @override
  Future<UserSession?> getSession() async {
    final raw = await _storage.read(key: _keySession);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserSession.fromJson(map);
    } catch (_) {
      // If corrupted or tampered, clear securely
      await clearSession();
      return null;
    }
  }

  @override
  Future<void> saveSession(UserSession session) async {
    final raw = jsonEncode(session.toJson());
    await _storage.write(key: _keySession, value: raw);
    await _storage.write(key: _keyAccessToken, value: session.accessToken);
    if (session.refreshToken != null && session.refreshToken!.isNotEmpty) {
      await _storage.write(key: _keyRefreshToken, value: session.refreshToken);
    } else {
      await _storage.delete(key: _keyRefreshToken);
    }
  }

  @override
  Future<void> clearSession() async {
    await _storage.delete(key: _keySession);
    await _storage.delete(key: _keyAccessToken);
    await _storage.delete(key: _keyRefreshToken);
  }
}
