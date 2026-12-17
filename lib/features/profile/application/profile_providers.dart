// Riverpod providers for profile and personalization state.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local_profile_repository.dart';
import '../domain/lockin_profile.dart';
import '../domain/personalization.dart';

final profileProvider = AsyncNotifierProvider<ProfileController, LockinProfile>(
  ProfileController.new,
);

final personalizationProvider =
    AsyncNotifierProvider<PersonalizationController, Personalization>(
      PersonalizationController.new,
    );

class ProfileController extends AsyncNotifier<LockinProfile> {
  @override
  Future<LockinProfile> build() =>
      ref.read(profileRepositoryProvider).loadProfile();

  Future<void> save(LockinProfile profile) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(profileRepositoryProvider).saveProfile(profile);
      return profile;
    });
  }

  Future<void> selectImage() async {
    final path = await ref
        .read(profileRepositoryProvider)
        .selectAndStoreProfileImage();
    if (path == null) return;
    final current = state.value;
    if (current != null) await save(current.copyWith(imagePath: path));
  }

  Future<void> removeImage() async {
    await ref.read(profileRepositoryProvider).removeProfileImage();
    final current = state.value;
    if (current != null) await save(current.copyWith(clearImage: true));
  }
}

class PersonalizationController extends AsyncNotifier<Personalization> {
  @override
  Future<Personalization> build() =>
      ref.read(profileRepositoryProvider).loadPersonalization();

  Future<void> save(Personalization personalization) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref
          .read(profileRepositoryProvider)
          .savePersonalization(personalization);
      return personalization;
    });
  }
}
