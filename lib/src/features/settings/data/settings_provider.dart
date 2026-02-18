import 'package:hive_flutter/hive_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../settings/domain/user_profile.dart';
import '../../settings/data/settings_repository.dart';

part 'settings_provider.g.dart';

@riverpod
SettingsRepository settingsRepository(SettingsRepositoryRef ref) {
  return SettingsRepository(Hive.box<UserProfile>('settings'));
  // Note: 'settings' box is generic? No, strict typed in main.dart: Hive.openBox<UserProfile>('settings')
  // Wait, in main.dart I used: await Hive.openBox<UserProfile>('settings');
  // So this is correct.
}

@riverpod
class UserProfileController extends _$UserProfileController {
  @override
  UserProfile? build() {
    final repository = ref.watch(settingsRepositoryProvider);
    return repository.getUserProfile();
  }

  Future<void> saveProfile(UserProfile profile) async {
    final repository = ref.read(settingsRepositoryProvider);
    await repository.saveUserProfile(profile);
    state = profile; // Optimistic update or just invalidate?
    // ref.invalidateSelf(); // reloading from Hive might be safer
  }
}
