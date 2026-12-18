import 'package:flutter/foundation.dart';

import '../services/secure_storage_service.dart';
import '../services/storage_service.dart';

class ProfileProvider extends ChangeNotifier {
  final StorageService storage;
  final SecureStorageService secureStorage;
  String displayName;
  String? memberId;

  ProfileProvider({
    required this.storage,
    required this.secureStorage,
    required this.displayName,
    required this.memberId,
  });

  Future<void> saveDisplayName(String value) async {
    displayName = value.trim().isEmpty ? 'Guest' : value.trim();
    notifyListeners();
    await storage.saveUsername(displayName);
  }

  Future<void> saveMemberId(String value) async {
    final id = value.trim();
    memberId = id.isEmpty ? null : id;
    notifyListeners();
    await secureStorage.saveMemberId(id);
  }
}
