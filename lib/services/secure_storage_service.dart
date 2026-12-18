import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const String memberIdKey = 'loyalty_member_id';

  final FlutterSecureStorage storage = const FlutterSecureStorage();

  Future<String?> readMemberId() async {
    try {
      return await storage.read(key: memberIdKey);
    } catch (e) {
      return null;
    }
  }

  Future<void> saveMemberId(String value) async {
    if (value.isEmpty) {
      await storage.delete(key: memberIdKey);
    } else {
      await storage.write(key: memberIdKey, value: value);
    }
  }
}
