import 'package:hive/hive.dart';
import 'package:mox2/domain/models/models.dart';

class UserRepository {
  static const String _boxName = 'users';
  static const String _currentUserKey = 'current_user_id';
  Box<UserProfile>? _box;

  Future<void> init() async {
    _box = await Hive.openBox<UserProfile>(_boxName);
  }

  Box<UserProfile> get box {
    if (_box == null || !_box!.isOpen) {
      throw Exception('UserRepository not initialized');
    }
    return _box!;
  }

  Future<void> saveUser(UserProfile user) async {
    await box.put(user.id, user);
  }

  UserProfile? getUser(String id) {
    return box.get(id);
  }

  Future<void> setCurrentUser(String userId) async {
    final prefs = await Hive.openBox('preferences');
    await prefs.put(_currentUserKey, userId);
  }

  Future<String?> getCurrentUserId() async {
    final prefs = await Hive.openBox('preferences');
    return prefs.get(_currentUserKey);
  }

  Future<UserProfile?> getCurrentUser() async {
    final userId = await getCurrentUserId();
    if (userId == null) return null;
    return getUser(userId);
  }

  Future<void> deleteUser(String id) async {
    await box.delete(id);
  }

  List<UserProfile> getAllUsers() {
    return box.values.toList();
  }
}
