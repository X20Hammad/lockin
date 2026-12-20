// Profile repository contracts for local and future cloud implementations.

import 'lockin_profile.dart';
import 'personalization.dart';

abstract interface class ProfileRepository {
  Future<LockinProfile> loadProfile();
  Future<void> saveProfile(LockinProfile profile);
  Future<Personalization> loadPersonalization();
  Future<void> savePersonalization(Personalization personalization);
  Future<String?> selectAndStoreProfileImage();
  Future<void> removeProfileImage();
}
