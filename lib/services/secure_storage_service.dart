import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Encrypted storage (iOS Keychain / Android KeyStore) for the loyalty
/// member ID - data that must not sit in plain SharedPreferences.
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _memberIdKey = 'loyalty_member_id';

  final FlutterSecureStorage _storage;

  Future<String?> readMemberId() async {
    try {
      return await _storage.read(key: _memberIdKey);
    } catch (_) {
      // Keystore can fail on some devices/emulators; never crash startup.
      return null;
    }
  }

  Future<void> saveMemberId(String value) async {
    if (value.isEmpty) {
      await _storage.delete(key: _memberIdKey);
    } else {
      await _storage.write(key: _memberIdKey, value: value);
    }
  }
}
