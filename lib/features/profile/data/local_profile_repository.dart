// SharedPreferences and local-document profile persistence.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/shared_preferences_provider.dart';
import '../domain/lockin_profile.dart';
import '../domain/personalization.dart';
import '../domain/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return LocalProfileRepository(ref.watch(sharedPreferencesProvider));
});

final class LocalProfileRepository implements ProfileRepository {
  LocalProfileRepository(this._preferences);

  final SharedPreferences _preferences;
  final ImagePicker _imagePicker = ImagePicker();

  static const _displayName = 'lockin_profile_display_name';
  static const _username = 'lockin_profile_username';
  static const _bio = 'lockin_profile_bio';
  static const _imagePath = 'lockin_profile_image_path';
  static const _goal = 'lockin_profile_productivity_goal';
  static const _focusMinutes = 'lockin_profile_preferred_focus_minutes';
  static const _dailyTaskGoal = 'lockin_profile_daily_task_goal';

  @override
  Future<LockinProfile> loadProfile() async {
    return LockinProfile(
      displayName: _preferences.getString(_displayName) ?? '',
      username: _preferences.getString(_username) ?? '',
      bio: _preferences.getString(_bio) ?? '',
      imagePath: _preferences.getString(_imagePath),
    );
  }

  @override
  Future<void> saveProfile(LockinProfile profile) async {
    await _preferences.setString(_displayName, profile.displayName.trim());
    await _preferences.setString(_username, profile.username.trim());
    await _preferences.setString(_bio, profile.bio.trim());
    if (profile.imagePath == null) {
      await _preferences.remove(_imagePath);
    } else {
      await _preferences.setString(_imagePath, profile.imagePath!);
    }
  }

  @override
  Future<Personalization> loadPersonalization() async {
    return Personalization(
      productivityGoal: _preferences.getString(_goal) ?? '',
      preferredFocusMinutes: _preferences.getInt(_focusMinutes) ?? 25,
      dailyTaskGoal: _preferences.getInt(_dailyTaskGoal) ?? 3,
    );
  }

  @override
  Future<void> savePersonalization(Personalization personalization) async {
    await _preferences.setString(
      _goal,
      personalization.productivityGoal.trim(),
    );
    await _preferences.setInt(
      _focusMinutes,
      personalization.preferredFocusMinutes,
    );
    await _preferences.setInt(_dailyTaskGoal, personalization.dailyTaskGoal);
  }

  @override
  Future<String?> selectAndStoreProfileImage() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 88,
    );
    if (picked == null) return null;

    final directory = await getApplicationDocumentsDirectory();
    final profileDirectory = Directory('${directory.path}/lockin_profile');
    if (!await profileDirectory.exists()) {
      await profileDirectory.create(recursive: true);
    }
    final destination = File(
      '${profileDirectory.path}/profile${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await File(picked.path).copy(destination.path);
    await removeProfileImage();
    await _preferences.setString(_imagePath, destination.path);
    return destination.path;
  }

  @override
  Future<void> removeProfileImage() async {
    final existing = _preferences.getString(_imagePath);
    if (existing != null && existing.isNotEmpty) {
      final file = File(existing);
      if (await file.exists()) await file.delete();
    }
    await _preferences.remove(_imagePath);
  }
}
