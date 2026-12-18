import 'package:flutter/foundation.dart';

import '../services/secure_storage_service.dart';
import '../services/storage_service.dart';

/// User name (SharedPreferences) + loyalty member ID (encrypted storage).
class ProfileProvider extends ChangeNotifier {
  ProfileProvider({
    required StorageService storage,
    required SecureStorageService secureStorage,
    required String displayName,
    required String? memberId,
  })  : _storage = storage,
        _secureStorage = secureStorage,
        _displayName = displayName,
        _memberId = memberId;

  final StorageService _storage;
  final SecureStorageService _secureStorage;
  String _displayName;
  String? _memberId;

  String get displayName => _displayName;

  String? get memberId => _memberId;

  Future<void> saveDisplayName(String value) async {
    final name = value.trim().isEmpty ? 'Guest' : value.trim();
    _displayName = name;
    notifyListeners();
    await _storage.saveUsername(name);
  }

  Future<void> saveMemberId(String value) async {
    final id = value.trim();
    _memberId = id.isEmpty ? null : id;
    notifyListeners();
    await _secureStorage.saveMemberId(id);
  }
}
