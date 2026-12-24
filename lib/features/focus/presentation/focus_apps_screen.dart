// Android app selection, accessibility disclosure, and service setup screen.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/interaction_preferences.dart';
import '../../../core/theme/lockin_colors.dart';
import '../../../core/theme/lockin_dimensions.dart';
import '../../../core/theme/lockin_spacing.dart';
import '../../../core/theme/lockin_typography.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../../../core/widgets/lockin_page.dart';
import '../application/focus_blocking_providers.dart';
import '../data/focus_blocking_platform.dart';
import '../domain/focus_blocking_status.dart';
import '../domain/installed_focus_app.dart';

/// Selects apps and guides Android users through explicit blocker setup.
class FocusAppsScreen extends ConsumerStatefulWidget {
  /// Creates the Focus app selection screen.
  const FocusAppsScreen({super.key});

  @override
  ConsumerState<FocusAppsScreen> createState() => _FocusAppsScreenState();
}

class _FocusAppsScreenState extends ConsumerState<FocusAppsScreen>
    with WidgetsBindingObserver {
  final _searchController = TextEditingController();
  List<InstalledFocusApp> _apps = const [];
  Set<String> _selectedPackages = {};
  FocusBlockingStatus? _status;
  String _query = '';
  String? _error;
  bool _loading = true;
  bool _saving = false;
  bool _openingSettings = false;

  FocusBlockingPlatform get _platform =>
      ref.read(focusBlockingPlatformProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final status = await _platform.getStatus();
      if (!status.supported) {
        if (mounted) {
          setState(() {
            _status = status;
            _apps = const [];
            _loading = false;
          });
        }
        return;
      }

      final apps = await _platform.listLaunchableApps();
      final availablePackages = apps.map((app) => app.packageName).toSet();
      final selected = status.selectedPackages.intersection(availablePackages);
      if (selected.length != status.selectedPackages.length) {
        await _platform.saveSelectedPackages(selected);
      }
      if (!mounted) return;
      setState(() {
        _status = status;
        _apps = apps;
        _selectedPackages = selected;
        _loading = false;
      });
      ref.invalidate(focusBlockingStatusProvider);
    } on PlatformException catch (error) {
      _showLoadError(error.message);
    } on MissingPluginException catch (error) {
      _showLoadError(error.message);
    } on FormatException catch (error) {
      _showLoadError(error.message);
    }
  }

  void _showLoadError(String? message) {
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = message ?? 'App blocking could not be loaded.';
    });
  }

  Future<void> _toggleApp(InstalledFocusApp app) async {
    if (_saving) return;
    final previous = _selectedPackages;
    final updated = {...previous};
    if (!updated.add(app.packageName)) updated.remove(app.packageName);

    setState(() {
      _selectedPackages = updated;
      _saving = true;
      _error = null;
    });
    try {
      await _platform.saveSelectedPackages(updated);
      ref.invalidate(focusBlockingStatusProvider);
    } on PlatformException catch (error) {
      _restoreSelection(previous, error.message);
    } on MissingPluginException catch (error) {
      _restoreSelection(previous, error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _restoreSelection(Set<String> previous, String? message) {
    if (!mounted) return;
    setState(() {
      _selectedPackages = previous;
      _error = message ?? 'The app selection could not be saved.';
    });
  }

  Future<void> _acceptDisclosureAndOpenSettings() async {
    if (_openingSettings) return;
    setState(() {
      _openingSettings = true;
      _error = null;
    });
    try {
      await _platform.setDisclosureAccepted(true);
      await _load();
      await _openAccessibilitySettings();
    } on PlatformException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on MissingPluginException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _openingSettings = false);
      ref.invalidate(focusBlockingStatusProvider);
    }
  }

  Future<void> _openAccessibilitySettings() async {
    try {
      await _platform.openAccessibilitySettings();
    } on PlatformException catch (error) {
      if (mounted) {
        setState(() {
          _error =
              error.message ??
              'Android Accessibility settings are unavailable.';
        });
      }
    } on MissingPluginException catch (error) {
      if (mounted) {
        setState(() {
          _error =
              error.message ??
              'Android Accessibility settings are unavailable.';
        });
      }
    }
  }

  Future<void> _withdrawConsent() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Turn off Lockin app blocking?'),
        content: const Text(
          'Lockin will stop using Accessibility events and immediately turn off blocking. The service remains enabled in Android Settings until you disable it there.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep enabled'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Withdraw consent'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _platform.setDisclosureAccepted(false);
      await _load();
    } on PlatformException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on MissingPluginException catch (error) {
      if (mounted) setState(() => _error = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    final apps = _apps
        .where((app) {
          return app.label.toLowerCase().contains(_query.toLowerCase());
        })
        .toList(growable: false);

    if (_loading) {
      return const LockinPage(
        contentWidth: LockinPageContentWidth.reading,
        bottomClearance: LockinPageBottomClearance.fullScreen,
        header: LockinPageHeader(title: 'App blocking'),
        body: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: LockinSpacing.space8),
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (status == null) {
      return LockinPage(
        contentWidth: LockinPageContentWidth.reading,
        bottomClearance: LockinPageBottomClearance.fullScreen,
        header: const LockinPageHeader(title: 'App blocking'),
        body: LockinEmptyState(
          icon: Icons.error_outline,
          title: 'App blocking could not be loaded',
          message: _error ?? 'App blocking could not be loaded.',
          actionLabel: 'Retry',
          onAction: _load,
          danger: true,
        ),
      );
    }

    if (!status.supported) {
      return const LockinPage(
        contentWidth: LockinPageContentWidth.reading,
        bottomClearance: LockinPageBottomClearance.fullScreen,
        header: LockinPageHeader(title: 'App blocking'),
        body: LockinEmptyState(
          icon: Icons.phone_android_outlined,
          title: 'App blocking is not available on iOS.',
          message: 'Apple does not provide a public iOS API for Lockin to detect and block other apps. Focus timers and all other Lockin features continue to work normally.',
        ),
      );
    }

    return _androidView(status, apps);
  }

  Widget _androidView(
    FocusBlockingStatus status,
    List<InstalledFocusApp> apps,
  ) {
    final enabled = status.accessibilityEnabled && status.disclosureAccepted;
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;

    return LockinPage(
      contentWidth: LockinPageContentWidth.reading,
      bottomClearance: LockinPageBottomClearance.fullScreen,
      header: const LockinPageHeader(title: 'App blocking'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LockinSectionHeading(title: 'Accessibility disclosure'),
          Text(
            'Why Lockin asks for Accessibility access',
            style: typography.titleM.copyWith(color: colors.ink),
          ),
          const SizedBox(height: LockinSpacing.space2),
          Text(
            'Lockin reads the package name of the app currently in the foreground and compares it with the apps you select below. During an active Focus session, a match displays a Lockin blocking screen. Installed app names and icons are used only to build this selection list.',
            style: typography.bodyM.copyWith(color: colors.inkSecondary),
          ),
          const SizedBox(height: LockinSpacing.space2),
          Text(
            'Lockin does not read screen text or content, messages, taps, passwords, or screenshots. This information stays on your device; Lockin does not upload or share it.',
            style: typography.bodyM.copyWith(color: colors.inkSecondary),
          ),
          const SizedBox(height: LockinSpacing.space2),
          Text(
            'You must manually enable Lockin in Android Accessibility settings. You can disable the service there at any time, or withdraw consent here. When disabled, app blocking will not work.',
            style: typography.bodyM.copyWith(color: colors.inkSecondary),
          ),
          const SizedBox(height: LockinSpacing.space4),
          if (!status.disclosureAccepted)
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: LockinDimensions.touchTarget,
              ),
              child: FilledButton.icon(
                onPressed: _openingSettings
                    ? null
                    : _acceptDisclosureAndOpenSettings,
                icon: const Icon(
                  Icons.verified_user_outlined,
                  size: LockinDimensions.iconControl,
                ),
                label: Text(
                  _openingSettings
                      ? 'Opening Android settings…'
                      : 'I understand — continue',
                ),
              ),
            )
          else ...[
            Row(
              children: [
                Icon(
                  enabled ? Icons.check_circle_outline : Icons.info_outline,
                  size: LockinDimensions.iconControl,
                  color: enabled ? colors.success : colors.info,
                ),
                const SizedBox(width: LockinSpacing.space2),
                Expanded(
                  child: Text(
                    enabled
                        ? 'Accessibility service enabled'
                        : 'Accessibility service not enabled',
                    style: typography.titleS.copyWith(color: colors.ink),
                  ),
                ),
              ],
            ),
            const SizedBox(height: LockinSpacing.space3),
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: LockinDimensions.touchTarget,
              ),
              child: OutlinedButton.icon(
                onPressed: _openingSettings ? null : _openAccessibilitySettings,
                icon: const Icon(
                  Icons.settings_outlined,
                  size: LockinDimensions.iconControl,
                ),
                label: const Text('Open Accessibility settings'),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: LockinDimensions.touchTarget,
                ),
                child: TextButton(
                  onPressed: _withdrawConsent,
                  child: const Text('Withdraw consent and stop blocking'),
                ),
              ),
            ),
          ],
          const SizedBox(height: LockinSpacing.space6),
          Divider(height: 1, thickness: 1, color: colors.border),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.pause_circle_outline,
                  size: LockinDimensions.iconControl,
                  color: colors.inkSecondary,
                ),
                const SizedBox(width: LockinSpacing.space3),
                Expanded(
                  child: Text(
                    'Selected apps are accessible while a session is paused. Ending a session, including from the blocking screen, turns blocking off immediately.',
                    style: typography.bodyS.copyWith(
                      color: colors.inkSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: colors.border),
          const LockinSectionHeading(title: 'Choose apps'),
          Text(
            '${_selectedPackages.length} selected',
            style: typography.titleS.copyWith(color: colors.ink),
          ),
          const SizedBox(height: LockinSpacing.space3),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Search installed apps',
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          const SizedBox(height: LockinSpacing.space2),
          Text(
            'Home launchers, Settings, phone and emergency handlers, and apps that provide Accessibility services are excluded.',
            style: typography.bodyS.copyWith(color: colors.inkSecondary),
          ),
          if (_error != null) ...[
            const SizedBox(height: LockinSpacing.space3),
            Text(
              _error!,
              style: typography.bodyS.copyWith(color: colors.danger),
            ),
          ],
          const SizedBox(height: LockinSpacing.space4),
        ],
      ),
      sections: [
        if (apps.isEmpty)
          SliverToBoxAdapter(
            child: LockinEmptyState(
              icon: Icons.apps_outlined,
              title: _query.isEmpty
                  ? 'No launchable apps are available to select.'
                  : 'No apps match “$_query”.',
            ),
          )
        else
          SliverList.separated(
            itemCount: apps.length,
            separatorBuilder: (_, _) =>
                Divider(height: 1, thickness: 1, color: colors.border),
            itemBuilder: (context, index) =>
                _appTile(apps[index], colors, typography, haptics),
          ),
      ],
    );
  }

  Widget _appTile(
    InstalledFocusApp app,
    LockinColors colors,
    LockinTypography typography,
    bool haptics,
  ) {
    final selected = _selectedPackages.contains(app.packageName);
    return Semantics(
      toggled: selected,
      label: app.label,
      child: InkWell(
        onTap: _saving
            ? null
            : () {
                lockinHaptic(
                  enabled: haptics,
                  kind: LockinHapticKind.selection,
                );
                _toggleApp(app);
              },
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: LockinDimensions.touchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: LockinSpacing.space3),
            child: Row(
              children: [
                _AppIcon(packageName: app.packageName),
                const SizedBox(width: LockinSpacing.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: typography.bodyL.copyWith(color: colors.ink),
                      ),
                      const SizedBox(height: LockinSpacing.space1),
                      Text(
                        app.packageName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: typography.bodyS.copyWith(
                          color: colors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: LockinSpacing.space2),
                ExcludeSemantics(
                  child: Switch.adaptive(
                    value: selected,
                    onChanged: _saving
                        ? null
                        : (_) {
                            lockinHaptic(
                              enabled: haptics,
                              kind: LockinHapticKind.selection,
                            );
                            _toggleApp(app);
                          },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppIcon extends ConsumerWidget {
  const _AppIcon({required this.packageName});

  final String packageName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icon = ref.watch(focusBlockingAppIconProvider(packageName));
    return SizedBox.square(
      dimension: 44,
      child: icon.when(
        loading: () => const Center(
          child: SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        error: (_, _) => const Icon(Icons.apps_outlined),
        data: (bytes) => bytes == null
            ? const Icon(Icons.apps_outlined)
            : Image.memory(bytes, fit: BoxFit.contain),
      ),
    );
  }
}
