// Android app selection, accessibility disclosure, and service setup screen.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/lockin_components.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [LockinEyebrow('Focus safeguards'), Text('App blocking')],
        ),
        leading: IconButton(
          tooltip: 'Back to Focus',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _status == null
            ? _loadErrorView()
            : !_status!.supported
            ? _unsupportedView()
            : _androidView(status!, apps),
      ),
    );
  }

  Widget _loadErrorView() => ListView(
    padding: const EdgeInsets.all(AppConstants.spacing16),
    children: [
      LockinPanel(
        child: Column(
          children: [
            const Icon(Icons.error_outline),
            const SizedBox(height: AppConstants.spacing8),
            Text(_error ?? 'App blocking could not be loaded.'),
            const SizedBox(height: AppConstants.spacing12),
            OutlinedButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _unsupportedView() => ListView(
    padding: const EdgeInsets.all(AppConstants.spacing16),
    children: [
      const LockinSectionHeading(
        title: 'Android-only capability',
        eyebrow: 'Platform support',
      ),
      LockinPanel(
        accent: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.phone_android_outlined,
              color: Theme.of(context).colorScheme.secondary,
              size: AppConstants.iconLarge,
            ),
            const SizedBox(height: AppConstants.spacing12),
            Text(
              'App blocking is not available on iOS.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppConstants.spacing8),
            const Text(
              'Apple does not provide a public iOS API for Lockin to detect and block other apps. Focus timers and all other Lockin features continue to work normally.',
            ),
          ],
        ),
      ),
    ],
  );

  Widget _androidView(
    FocusBlockingStatus status,
    List<InstalledFocusApp> apps,
  ) {
    final enabled = status.accessibilityEnabled && status.disclosureAccepted;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spacing16,
        AppConstants.spacing8,
        AppConstants.spacing16,
        AppConstants.spacing32,
      ),
      children: [
        const LockinSectionHeading(
          title: 'Transparent, on-device protection',
          eyebrow: 'Accessibility disclosure',
        ),
        LockinPanel(
          accent: !status.disclosureAccepted,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Why Lockin asks for Accessibility access',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppConstants.spacing8),
              const Text(
                'Lockin reads the package name of the app currently in the foreground and compares it with the apps you select below. During an active Focus session, a match displays a Lockin blocking screen. Installed app names and icons are used only to build this selection list.',
              ),
              const SizedBox(height: AppConstants.spacing8),
              const Text(
                'Lockin does not read screen text or content, messages, taps, passwords, or screenshots. This information stays on your device; Lockin does not upload or share it.',
              ),
              const SizedBox(height: AppConstants.spacing8),
              const Text(
                'You must manually enable Lockin in Android Accessibility settings. You can disable the service there at any time, or withdraw consent here. When disabled, app blocking will not work.',
              ),
              const SizedBox(height: AppConstants.spacing16),
              if (!status.disclosureAccepted)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _openingSettings
                        ? null
                        : _acceptDisclosureAndOpenSettings,
                    icon: const Icon(Icons.verified_user_outlined),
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
                      color: enabled
                          ? Theme.of(context).colorScheme.secondary
                          : Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: AppConstants.spacing8),
                    Expanded(
                      child: Text(
                        enabled
                            ? 'Accessibility service enabled'
                            : 'Accessibility service not enabled',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacing12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _openingSettings
                        ? null
                        : _openAccessibilitySettings,
                    icon: const Icon(Icons.settings_outlined),
                    label: const Text('Open Accessibility settings'),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: _withdrawConsent,
                    child: const Text('Withdraw consent and stop blocking'),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppConstants.spacing16),
        LockinPanel(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.pause_circle_outline,
                color: Theme.of(context).colorScheme.secondary,
              ),
              const SizedBox(width: AppConstants.spacing12),
              const Expanded(
                child: Text(
                  'Selected apps are accessible while a session is paused. Ending a session, including from the blocking screen, turns blocking off immediately.',
                ),
              ),
            ],
          ),
        ),
        const LockinSectionHeading(
          title: 'Choose apps',
          eyebrow: 'Selected apps',
        ),
        LockinPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_selectedPackages.length} selected',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppConstants.spacing12),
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
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(
            top: AppConstants.spacing8,
            left: AppConstants.spacing8,
            right: AppConstants.spacing8,
          ),
          child: Text(
            'Home launchers, Settings, phone and emergency handlers, and apps that provide Accessibility services are excluded.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppConstants.spacing12),
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        if (apps.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacing24),
            child: Text(
              _query.isEmpty
                  ? 'No launchable apps are available to select.'
                  : 'No apps match “$_query”.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else
          for (final app in apps) _appTile(app),
      ],
    );
  }

  Widget _appTile(InstalledFocusApp app) {
    final selected = _selectedPackages.contains(app.packageName);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppConstants.spacing8),
      child: AnimatedContainer(
        duration: AppConstants.durationShort,
        decoration: BoxDecoration(
          color: selected
              ? scheme.primaryContainer.withValues(alpha: 0.48)
              : scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppConstants.radius12),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        child: ListTile(
          enabled: !_saving,
          onTap: () => _toggleApp(app),
          leading: _AppIcon(packageName: app.packageName),
          title: Text(app.label, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            app.packageName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            child: Icon(
              selected ? Icons.check_circle : Icons.circle_outlined,
              key: ValueKey(selected),
              color: selected ? scheme.secondary : scheme.outline,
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
