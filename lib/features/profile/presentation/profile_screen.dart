// Profile editing, personalization, and gamification showcase.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../auth/application/auth_controller.dart';
import '../../gamification/data/gamification_service.dart';
import '../../gamification/domain/gamification_snapshot.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../application/profile_providers.dart';
import '../domain/lockin_profile.dart';
import '../domain/personalization.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _displayName = TextEditingController();
  final _username = TextEditingController();
  final _bio = TextEditingController();
  final _goal = TextEditingController();
  bool _initialized = false;
  bool _saving = false;
  int _focusMinutes = 25;
  int _dailyGoal = 3;

  @override
  void dispose() {
    _displayName.dispose();
    _username.dispose();
    _bio.dispose();
    _goal.dispose();
    super.dispose();
  }

  void _initialize(LockinProfile profile, Personalization preferences) {
    if (_initialized) return;
    _initialized = true;
    _displayName.text = profile.displayName;
    _username.text = profile.username;
    _bio.text = profile.bio;
    _goal.text = preferences.productivityGoal;
    _focusMinutes = preferences.preferredFocusMinutes;
    _dailyGoal = preferences.dailyTaskGoal;
  }

  Future<void> _saveProfile(LockinProfile current) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(profileProvider.notifier)
          .save(
            current.copyWith(
              displayName: _displayName.text,
              username: _username.text,
              bio: _bio.text,
            ),
          );
      await ref
          .read(personalizationProvider.notifier)
          .save(
            Personalization(
              productivityGoal: _goal.text,
              preferredFocusMinutes: _focusMinutes,
              dailyTaskGoal: _dailyGoal,
            ),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile and preferences saved.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final preferences = ref.watch(personalizationProvider);
    final gamification = ref.watch(gamificationSnapshotProvider);
    final auth = ref.watch(authControllerProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [LockinEyebrow('Personal'), Text('Profile')],
        ),
      ),
      body: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Could not load profile.')),
        data: (profileValue) => preferences.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              const Center(child: Text('Could not load preferences.')),
          data: (preferenceValue) {
            _initialize(profileValue, preferenceValue);
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spacing16,
                AppConstants.spacing8,
                AppConstants.spacing16,
                AppConstants.spacing32,
              ),
              children: [
                LockinPanel(
                  accent: true,
                  child: Row(
                    children: [
                      _ProfileAvatar(profile: profileValue),
                      const SizedBox(width: AppConstants.spacing16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profileValue.displayName.isEmpty
                                  ? 'Lockin member'
                                  : profileValue.displayName,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            if (profileValue.username.isNotEmpty)
                              Text(
                                '@${profileValue.username}',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: scheme.secondary),
                              ),
                            const SizedBox(height: AppConstants.spacing4),
                            Text(
                              auth.isAuthenticated
                                  ? 'Authenticated account'
                                  : 'Guest / Local account',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacing12),
                Wrap(
                  spacing: AppConstants.spacing8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _saving
                          ? null
                          : () => ref
                                .read(profileProvider.notifier)
                                .selectImage(),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Choose photo'),
                    ),
                    if (profileValue.imagePath != null)
                      TextButton(
                        onPressed: _saving
                            ? null
                            : () => ref
                                  .read(profileProvider.notifier)
                                  .removeImage(),
                        child: const Text('Remove'),
                      ),
                  ],
                ),
                const LockinSectionHeading(
                  title: 'Personal details',
                  eyebrow: 'Profile',
                ),
                LockinPanel(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _displayName,
                          decoration: const InputDecoration(
                            labelText: 'Display name',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                          maxLength: 40,
                          validator: (value) {
                            final text = value?.trim() ?? '';
                            if (text.isEmpty) return 'Enter a display name.';
                            return null;
                          },
                        ),
                        TextFormField(
                          controller: _username,
                          decoration: const InputDecoration(
                            labelText: 'Username',
                            prefixIcon: Icon(Icons.alternate_email),
                          ),
                          maxLength: 30,
                          validator: (value) {
                            final text = value?.trim() ?? '';
                            if (text.isEmpty) return 'Enter a username.';
                            if (!RegExp(r'^[a-zA-Z0-9_.]+$').hasMatch(text)) {
                              return 'Use letters, numbers, dots, or underscores.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppConstants.spacing8),
                        TextFormField(
                          controller: _bio,
                          decoration: const InputDecoration(
                            labelText: 'Short bio',
                            alignLabelWithHint: true,
                          ),
                          maxLines: 3,
                          maxLength: 160,
                        ),
                        const SizedBox(height: AppConstants.spacing16),
                        Text(
                          'Personal goals',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppConstants.spacing8),
                        TextFormField(
                          controller: _goal,
                          decoration: const InputDecoration(
                            labelText: 'Productivity goal',
                            hintText:
                                'Build consistency and finish important work',
                          ),
                          maxLength: 160,
                        ),
                        const SizedBox(height: AppConstants.spacing16),
                        Text(
                          'Preferred Focus duration',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        DropdownButtonFormField<int>(
                          initialValue: _focusMinutes,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.timer_outlined),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 15,
                              child: Text('15 minutes'),
                            ),
                            DropdownMenuItem(
                              value: 25,
                              child: Text('25 minutes'),
                            ),
                            DropdownMenuItem(
                              value: 45,
                              child: Text('45 minutes'),
                            ),
                            DropdownMenuItem(
                              value: 60,
                              child: Text('60 minutes'),
                            ),
                          ],
                          onChanged: _saving
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() => _focusMinutes = value);
                                  }
                                },
                        ),
                        const SizedBox(height: AppConstants.spacing16),
                        Text(
                          'Daily task goal',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Slider(
                          value: _dailyGoal.toDouble(),
                          min: 1,
                          max: 10,
                          divisions: 9,
                          label: '$_dailyGoal tasks',
                          onChanged: _saving
                              ? null
                              : (value) {
                                  setState(() => _dailyGoal = value.round());
                                },
                        ),
                        FilledButton.icon(
                          onPressed: _saving
                              ? null
                              : () => _saveProfile(profileValue),
                          icon: const Icon(Icons.save_outlined),
                          label: _saving
                              ? const Text('Saving...')
                              : const Text('Save profile'),
                        ),
                      ],
                    ),
                  ),
                ),
                gamification.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(AppConstants.spacing24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (snapshot) => _GamificationSection(snapshot: snapshot),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.profile});

  final LockinProfile profile;

  @override
  Widget build(BuildContext context) {
    final imagePath = profile.imagePath;
    final imageExists = imagePath != null && File(imagePath).existsSync();
    return CircleAvatar(
      radius: 36,
      backgroundImage: imageExists ? FileImage(File(imagePath)) : null,
      child: imageExists ? null : const Icon(Icons.person_outline, size: 36),
    );
  }
}

class _GamificationSection extends StatelessWidget {
  const _GamificationSection({required this.snapshot});

  final GamificationSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final level = snapshot.level;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LockinSectionHeading(title: 'Progress', eyebrow: 'Gamification'),
        LockinPanel(
          accent: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.bolt, color: scheme.secondary),
                  const SizedBox(width: AppConstants.spacing8),
                  Text(
                    'Level ${level.level}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  Text('${level.totalXp} XP'),
                ],
              ),
              const SizedBox(height: AppConstants.spacing12),
              TweenAnimationBuilder<double>(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : AppConstants.durationMedium,
                tween: Tween(begin: 0, end: level.progress),
                builder: (context, value, _) =>
                    LinearProgressIndicator(value: value),
              ),
              const SizedBox(height: AppConstants.spacing8),
              Text(
                '${level.xpIntoLevel} / ${level.xpRequired} XP to Level ${level.level + 1}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const LockinSectionHeading(
          title: 'Achievements',
          eyebrow: 'Unlocked history',
        ),
        for (final achievement in snapshot.achievements)
          LockinAchievementUnlock(
            unlocked: achievement.isUnlocked,
            child: Card(
              child: ListTile(
                leading: Icon(
                  achievement.isUnlocked ? Icons.verified : Icons.lock_outline,
                  color: achievement.isUnlocked
                      ? scheme.secondary
                      : scheme.onSurfaceVariant,
                ),
                title: Text(achievement.definition.title),
                subtitle: Text(
                  achievement.isUnlocked
                      ? '${achievement.definition.description} · Unlocked ${achievement.unlockedAt}'
                      : achievement.definition.description,
                ),
              ),
            ),
          ),
        const LockinSectionHeading(
          title: 'Challenges',
          eyebrow: 'Actual progress',
        ),
        for (final challenge in snapshot.challenges)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacing16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          challenge.definition.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Text(challenge.definition.period),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacing4),
                  Text(challenge.definition.description),
                  const SizedBox(height: AppConstants.spacing12),
                  LinearProgressIndicator(value: challenge.progress),
                  const SizedBox(height: AppConstants.spacing8),
                  Text(
                    '${challenge.current} / ${challenge.definition.target}'
                    '${challenge.completed ? ' · Complete' : ''}',
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
