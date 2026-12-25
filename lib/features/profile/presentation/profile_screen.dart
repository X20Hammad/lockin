// Profile editing, personalization preferences, and quiet gamification metadata.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/interaction_preferences.dart';
import '../../../core/theme/lockin_colors.dart';
import '../../../core/theme/lockin_dimensions.dart';
import '../../../core/theme/lockin_layout.dart';
import '../../../core/theme/lockin_spacing.dart';
import '../../../core/theme/lockin_typography.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../../../core/widgets/lockin_page.dart';
import '../../auth/application/auth_controller.dart';
import '../../gamification/data/gamification_service.dart';
import '../../gamification/domain/gamification_snapshot.dart';
import '../application/profile_providers.dart';
import '../domain/lockin_profile.dart';
import '../domain/personalization.dart';

/// Full-screen profile editor for identity, goals, focus preferences, and progress.
class ProfileScreen extends ConsumerStatefulWidget {
  /// Creates the profile screen.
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
  int? _dailyGoalBeforeDrag;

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
        lockinHaptic(
          enabled: ref.read(interactionPreferencesProvider).hapticsEnabled,
          success: true,
        );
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
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;
    final topPadding =
        LockinLayout.of(context).windowClass == LockinWindowClass.compact
        ? LockinSpacing.space4
        : LockinSpacing.space5;

    return LockinPage(
      contentWidth: LockinPageContentWidth.form,
      bottomClearance: LockinPageBottomClearance.fullScreen,
      appBarTitle: 'Profile',
      body: Padding(
        padding: EdgeInsets.only(top: topPadding),
        child: profile.when(
          loading: () => const _ProfileSkeleton(),
          error: (_, _) => const LockinEmptyState(
            icon: Icons.error_outline,
            title: 'Could not load profile.',
            danger: true,
          ),
          data: (profileValue) => preferences.when(
            loading: () => const _ProfileSkeleton(),
            error: (_, _) => const LockinEmptyState(
              icon: Icons.error_outline,
              title: 'Could not load preferences.',
              danger: true,
            ),
            data: (preferenceValue) {
              _initialize(profileValue, preferenceValue);
              return _ProfileForm(
                formKey: _formKey,
                profile: profileValue,
                displayName: _displayName,
                username: _username,
                bio: _bio,
                goal: _goal,
                focusMinutes: _focusMinutes,
                dailyGoal: _dailyGoal,
                saving: _saving,
                isAuthenticated: auth.isAuthenticated,
                gamification: gamification,
                onChoosePhoto: _saving
                    ? null
                    : () {
                        lockinHaptic(
                          enabled: haptics,
                          kind: LockinHapticKind.light,
                        );
                        ref.read(profileProvider.notifier).selectImage();
                      },
                onRemovePhoto: _saving
                    ? null
                    : () {
                        lockinHaptic(
                          enabled: haptics,
                          kind: LockinHapticKind.light,
                        );
                        ref.read(profileProvider.notifier).removeImage();
                      },
                onFocusMinutesChanged: _saving
                    ? null
                    : (value) {
                        if (value == null || value == _focusMinutes) return;
                        lockinHaptic(
                          enabled: haptics,
                          kind: LockinHapticKind.selection,
                        );
                        setState(() => _focusMinutes = value);
                      },
                onDailyGoalDragStart: _saving
                    ? null
                    : (_) => _dailyGoalBeforeDrag = _dailyGoal,
                onDailyGoalChanged: _saving
                    ? null
                    : (value) => setState(() => _dailyGoal = value.round()),
                onDailyGoalDragEnd: _saving
                    ? null
                    : (value) {
                        final previous = _dailyGoalBeforeDrag;
                        _dailyGoalBeforeDrag = null;
                        if (previous == null || value.round() == previous) {
                          return;
                        }
                        lockinHaptic(
                          enabled: haptics,
                          kind: LockinHapticKind.selection,
                        );
                      },
                onSave: _saving ? null : () => _saveProfile(profileValue),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ProfileForm extends StatelessWidget {
  const _ProfileForm({
    required this.formKey,
    required this.profile,
    required this.displayName,
    required this.username,
    required this.bio,
    required this.goal,
    required this.focusMinutes,
    required this.dailyGoal,
    required this.saving,
    required this.isAuthenticated,
    required this.gamification,
    required this.onChoosePhoto,
    required this.onRemovePhoto,
    required this.onFocusMinutesChanged,
    required this.onDailyGoalDragStart,
    required this.onDailyGoalChanged,
    required this.onDailyGoalDragEnd,
    required this.onSave,
  });

  final GlobalKey<FormState> formKey;
  final LockinProfile profile;
  final TextEditingController displayName;
  final TextEditingController username;
  final TextEditingController bio;
  final TextEditingController goal;
  final int focusMinutes;
  final int dailyGoal;
  final bool saving;
  final bool isAuthenticated;
  final AsyncValue<GamificationSnapshot> gamification;
  final VoidCallback? onChoosePhoto;
  final VoidCallback? onRemovePhoto;
  final ValueChanged<int?>? onFocusMinutesChanged;
  final ValueChanged<double>? onDailyGoalDragStart;
  final ValueChanged<double>? onDailyGoalChanged;
  final ValueChanged<double>? onDailyGoalDragEnd;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ProfileAvatar(profile: profile),
            const SizedBox(width: LockinSpacing.space4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.displayName.isEmpty
                        ? 'Lockin member'
                        : profile.displayName,
                    style: typography.titleL.copyWith(color: colors.ink),
                  ),
                  if (profile.username.isNotEmpty) ...[
                    const SizedBox(height: LockinSpacing.space1),
                    Text(
                      '@${profile.username}',
                      style: typography.bodyM.copyWith(
                        color: colors.inkSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: LockinSpacing.space1),
                  Text(
                    isAuthenticated
                        ? 'Authenticated account'
                        : 'Guest / Local account',
                    style: typography.bodyS.copyWith(
                      color: colors.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: LockinSpacing.space4),
        Wrap(
          spacing: LockinSpacing.space2,
          runSpacing: LockinSpacing.space1,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton.icon(
              onPressed: onChoosePhoto,
              style: TextButton.styleFrom(
                minimumSize: const Size(
                  LockinDimensions.touchTarget,
                  LockinDimensions.touchTarget,
                ),
              ),
              icon: Icon(
                Icons.photo_library_outlined,
                size: LockinDimensions.iconControl,
                color: colors.inkSecondary,
              ),
              label: const Text('Choose photo'),
            ),
            if (profile.imagePath != null)
              TextButton(
                onPressed: onRemovePhoto,
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    LockinDimensions.touchTarget,
                    LockinDimensions.touchTarget,
                  ),
                ),
                child: const Text('Remove'),
              ),
          ],
        ),
        const SizedBox(height: LockinSpacing.space6),
        Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LockinFormSectionLabel('Personal details'),
              const SizedBox(height: LockinSpacing.space3),
              TextFormField(
                controller: displayName,
                maxLength: 40,
                style: typography.bodyL.copyWith(color: colors.ink),
                cursorColor: colors.ink,
                decoration: InputDecoration(
                  labelText: 'Display name',
                  prefixIcon: Icon(
                    Icons.badge_outlined,
                    size: LockinDimensions.iconControl,
                    color: colors.inkSecondary,
                  ),
                ),
                errorBuilder: _profileFieldErrorBuilder,
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Enter a display name.';
                  return null;
                },
              ),
              const SizedBox(height: LockinSpacing.space4),
              TextFormField(
                controller: username,
                maxLength: 30,
                style: typography.bodyL.copyWith(color: colors.ink),
                cursorColor: colors.ink,
                decoration: InputDecoration(
                  labelText: 'Username',
                  prefixIcon: Icon(
                    Icons.alternate_email,
                    size: LockinDimensions.iconControl,
                    color: colors.inkSecondary,
                  ),
                ),
                errorBuilder: _profileFieldErrorBuilder,
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Enter a username.';
                  if (!RegExp(r'^[a-zA-Z0-9_.]+$').hasMatch(text)) {
                    return 'Use letters, numbers, dots, or underscores.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: LockinSpacing.space4),
              TextFormField(
                controller: bio,
                maxLength: 160,
                maxLines: 3,
                style: typography.bodyL.copyWith(color: colors.ink),
                cursorColor: colors.ink,
                decoration: const InputDecoration(
                  labelText: 'Short bio',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: LockinSpacing.space8),
              const LockinFormSectionLabel('Personal goals'),
              const SizedBox(height: LockinSpacing.space3),
              TextFormField(
                controller: goal,
                maxLength: 160,
                style: typography.bodyL.copyWith(color: colors.ink),
                cursorColor: colors.ink,
                decoration: const InputDecoration(
                  labelText: 'Productivity goal',
                  hintText: 'Build consistency and finish important work',
                ),
              ),
              const SizedBox(height: LockinSpacing.space8),
              const LockinFormSectionLabel('Focus preferences'),
              const SizedBox(height: LockinSpacing.space3),
              DropdownButtonFormField<int>(
                initialValue: focusMinutes,
                isExpanded: true,
                style: typography.bodyL.copyWith(color: colors.ink),
                decoration: InputDecoration(
                  labelText: 'Preferred Focus duration',
                  prefixIcon: Icon(
                    Icons.timer_outlined,
                    size: LockinDimensions.iconControl,
                    color: colors.inkSecondary,
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 15, child: Text('15 minutes')),
                  DropdownMenuItem(value: 25, child: Text('25 minutes')),
                  DropdownMenuItem(value: 45, child: Text('45 minutes')),
                  DropdownMenuItem(value: 60, child: Text('60 minutes')),
                ],
                onChanged: saving ? null : onFocusMinutesChanged,
              ),
              const SizedBox(height: LockinSpacing.space4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Daily task goal',
                      style: typography.titleS.copyWith(color: colors.ink),
                    ),
                  ),
                  const SizedBox(width: LockinSpacing.space2),
                  Text(
                    '$dailyGoal tasks',
                    style: typography.bodyS.copyWith(
                      color: colors.inkSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: LockinSpacing.space1),
              Semantics(
                label: 'Daily task goal',
                child: Slider(
                  value: dailyGoal.toDouble(),
                  min: 1,
                  max: 10,
                  divisions: 9,
                  label: '$dailyGoal tasks',
                  onChangeStart: saving ? null : onDailyGoalDragStart,
                  onChanged: saving ? null : onDailyGoalChanged,
                  onChangeEnd: saving ? null : onDailyGoalDragEnd,
                ),
              ),
              const SizedBox(height: LockinSpacing.space8),
              FilledButton.icon(
                onPressed: onSave,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(
                    LockinDimensions.minButtonHeight,
                  ),
                ),
                icon: saving
                    ? SizedBox.square(
                        dimension: LockinDimensions.iconControl,
                        child: Semantics(
                          label: 'Saving profile',
                          child: ExcludeSemantics(
                            child: CircularProgressIndicator(
                              strokeWidth: LockinSpacing.focusRingWidth,
                              color: colors.progressFill,
                            ),
                          ),
                        ),
                      )
                    : const Icon(
                        Icons.save_outlined,
                        size: LockinDimensions.iconControl,
                      ),
                label: Text(saving ? 'Saving...' : 'Save profile'),
              ),
            ],
          ),
        ),
        gamification.when(
          loading: () => const Padding(
            padding: EdgeInsets.only(top: LockinSpacing.space8),
            child: _GamificationSkeleton(),
          ),
          error: (_, _) => const SizedBox.shrink(),
          data: (snapshot) => _GamificationSection(snapshot: snapshot),
        ),
      ],
    );
  }
}

Widget _profileFieldErrorBuilder(BuildContext context, String errorText) {
  return _ProfileFieldError(message: errorText);
}

class _ProfileFieldError extends StatelessWidget {
  const _ProfileFieldError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Semantics(
      label: 'Error: $message',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline,
              size: LockinDimensions.iconInline,
              color: colors.danger,
            ),
            const SizedBox(width: LockinSpacing.space1),
            Expanded(
              child: Text(
                message,
                style: typography.bodyS.copyWith(color: colors.danger),
              ),
            ),
          ],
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
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final imagePath = profile.imagePath;
    final imageExists = imagePath != null && File(imagePath).existsSync();
    final name = profile.displayName.trim();
    final initial = name.isEmpty
        ? 'L'
        : String.fromCharCode(name.runes.first).toUpperCase();
    return Semantics(
      image: true,
      label: 'Profile photo',
      child: ExcludeSemantics(
        child: Container(
          width: LockinDimensions.avatarLarge,
          height: LockinDimensions.avatarLarge,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.surfaceMuted,
            border: Border.all(
              color: colors.border,
              width: LockinSpacing.hairline,
            ),
            image: imageExists
                ? DecorationImage(
                    image: FileImage(File(imagePath)),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: imageExists
              ? null
              : Text(
                  initial,
                  style: typography.titleL.copyWith(color: colors.inkSecondary),
                ),
        ),
      ),
    );
  }
}

class _GamificationSection extends StatelessWidget {
  const _GamificationSection({required this.snapshot});

  final GamificationSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final level = snapshot.level;
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final progress = level.progress.isFinite
        ? level.progress.clamp(0.0, 1.0).toDouble()
        : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LockinSectionHeading(title: 'Progress', eyebrow: 'Gamification'),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                'Level ${level.level}',
                style: typography.labelL.copyWith(color: colors.ink),
              ),
            ),
            const SizedBox(width: LockinSpacing.space2),
            Text(
              '${level.totalXp} XP',
              style: typography.bodyS.copyWith(color: colors.inkSecondary),
            ),
          ],
        ),
        const SizedBox(height: LockinSpacing.space2),
        Semantics(
          label: 'Level ${level.level} progress: ${(progress * 100).round()}%',
          child: ExcludeSemantics(
            child: LinearProgressIndicator(
              value: progress,
              minHeight: LockinSpacing.indicatorHeight,
              color: colors.progressFill,
              backgroundColor: colors.progressTrack,
            ),
          ),
        ),
        const SizedBox(height: LockinSpacing.space2),
        Text(
          '${level.xpIntoLevel} / ${level.xpRequired} XP to Level '
          '${level.level + 1}',
          style: typography.bodyS.copyWith(color: colors.inkSecondary),
        ),
        const LockinSectionHeading(
          title: 'Achievements',
          eyebrow: 'Unlocked history',
        ),
        _QuietGroup(
          children: [
            for (final achievement in snapshot.achievements)
              _AchievementRow(achievement: achievement),
          ],
        ),
        const LockinSectionHeading(
          title: 'Challenges',
          eyebrow: 'Actual progress',
        ),
        _QuietGroup(
          children: [
            for (final challenge in snapshot.challenges)
              _ChallengeRow(progress: challenge),
          ],
        ),
      ],
    );
  }
}

class _AchievementRow extends StatelessWidget {
  const _AchievementRow({required this.achievement});

  final AchievementState achievement;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final unlocked = achievement.isUnlocked;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: LockinDimensions.settingRowMinHeight,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Icon(
                unlocked ? Icons.verified_outlined : Icons.lock_outline,
                size: LockinDimensions.iconControl,
                color: unlocked ? colors.ink : colors.inkSecondary,
              ),
            ),
            const SizedBox(width: LockinSpacing.space2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    achievement.definition.title,
                    style: typography.bodyL.copyWith(color: colors.ink),
                  ),
                  const SizedBox(height: LockinSpacing.space1),
                  Text(
                    unlocked
                        ? '${achievement.definition.description} · '
                              'Unlocked ${achievement.unlockedAt}'
                        : achievement.definition.description,
                    style: typography.bodyS.copyWith(
                      color: colors.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChallengeRow extends StatelessWidget {
  const _ChallengeRow({required this.progress});

  final ChallengeProgress progress;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final value = progress.progress.isFinite
        ? progress.progress.clamp(0.0, 1.0).toDouble()
        : 0.0;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: LockinDimensions.settingRowMinHeight,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    progress.definition.title,
                    style: typography.bodyL.copyWith(color: colors.ink),
                  ),
                ),
                const SizedBox(width: LockinSpacing.space2),
                Text(
                  progress.definition.period,
                  style: typography.bodyS.copyWith(color: colors.inkSecondary),
                ),
              ],
            ),
            const SizedBox(height: LockinSpacing.space1),
            Text(
              progress.definition.description,
              style: typography.bodyS.copyWith(color: colors.inkSecondary),
            ),
            const SizedBox(height: LockinSpacing.space2),
            Semantics(
              label:
                  '${progress.definition.title} progress: '
                  '${(value * 100).round()}%',
              child: ExcludeSemantics(
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: LockinSpacing.indicatorHeight,
                  color: colors.progressFill,
                  backgroundColor: colors.progressTrack,
                ),
              ),
            ),
            const SizedBox(height: LockinSpacing.space2),
            Text(
              '${progress.current} / ${progress.definition.target}'
              '${progress.completed ? ' · Complete' : ''}',
              style: typography.bodyS.copyWith(color: colors.inkSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuietGroup extends StatelessWidget {
  const _QuietGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Hairline(),
        for (var index = 0; index < children.length; index++) ...[
          if (index > 0) const _Hairline(),
          children[index],
        ],
        const _Hairline(),
      ],
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    return SizedBox(
      height: LockinSpacing.hairline,
      child: ColoredBox(color: colors.border),
    );
  }
}

class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading profile',
      child: const ExcludeSemantics(
        child: Column(
          key: ValueKey<String>('profile-skeleton'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LockinSkeleton(
                  height: LockinDimensions.avatarLarge,
                  width: LockinDimensions.avatarLarge,
                ),
                SizedBox(width: LockinSpacing.space4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LockinSkeleton(height: 20, width: 140),
                      SizedBox(height: LockinSpacing.space2),
                      LockinSkeleton(height: 16, width: 100),
                      SizedBox(height: LockinSpacing.space2),
                      LockinSkeleton(height: 12, width: 140),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: LockinSpacing.space6),
            Align(
              alignment: Alignment.centerLeft,
              child: LockinSkeleton(height: 20, width: 160),
            ),
            SizedBox(height: LockinSpacing.space3),
            LockinSkeleton(height: LockinDimensions.fieldHeight),
            SizedBox(height: LockinSpacing.space4),
            LockinSkeleton(height: LockinDimensions.fieldHeight),
            SizedBox(height: LockinSpacing.space4),
            LockinSkeleton(height: 96),
            SizedBox(height: LockinSpacing.space8),
            Align(
              alignment: Alignment.centerLeft,
              child: LockinSkeleton(height: 20, width: 140),
            ),
            SizedBox(height: LockinSpacing.space3),
            LockinSkeleton(height: LockinDimensions.fieldHeight),
            SizedBox(height: LockinSpacing.space4),
            LockinSkeleton(height: LockinDimensions.fieldHeight),
            SizedBox(height: LockinSpacing.space4),
            LockinSkeleton(height: LockinDimensions.fieldHeight),
          ],
        ),
      ),
    );
  }
}

class _GamificationSkeleton extends StatelessWidget {
  const _GamificationSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading progress',
      child: const ExcludeSemantics(
        child: Column(
          key: ValueKey<String>('profile-gamification-skeleton'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: LockinSkeleton(height: 20, width: 140),
            ),
            SizedBox(height: LockinSpacing.space3),
            Align(
              alignment: Alignment.centerLeft,
              child: LockinSkeleton(height: 16, width: 100),
            ),
            SizedBox(height: LockinSpacing.space2),
            LockinSkeleton(height: LockinSpacing.indicatorHeight),
            SizedBox(height: LockinSpacing.space2),
            Align(
              alignment: Alignment.centerLeft,
              child: LockinSkeleton(height: 14, width: 200),
            ),
          ],
        ),
      ),
    );
  }
}
