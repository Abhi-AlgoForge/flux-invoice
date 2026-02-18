import 'package:hive_flutter/hive_flutter.dart';
import '../domain/user_profile.dart';

class SettingsRepository {
  final Box<UserProfile> _box;

  SettingsRepository(this._box);

  UserProfile? getUserProfile() {
    if (_box.isEmpty) return null;
    return _box.getAt(0); // We only store one profile
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    if (_box.isEmpty) {
      await _box.add(profile);
    } else {
      await _box.putAt(0, profile);
    }
  }

  bool get hasProfile => _box.isNotEmpty;
}
