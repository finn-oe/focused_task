import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focused_task/core/l10n/l10n.dart';
import 'package:focused_task/core/providers/app_providers.dart';
import 'package:focused_task/core/services/focus_guard.dart';
import 'package:focused_task/core/ui/keyboard.dart';

/// Settings → Focus → App blocker (#7), Android only.
class AppBlockerScreen extends ConsumerStatefulWidget {
  const AppBlockerScreen({super.key});

  @override
  ConsumerState<AppBlockerScreen> createState() => _AppBlockerScreenState();
}

class _AppBlockerScreenState extends ConsumerState<AppBlockerScreen> {
  late final AppLifecycleListener _lifecycle;

  /// The field keeps its text when the lazy list drops it while scrolling.
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => ref.read(appBlockerNotifierProvider.notifier).refreshAccess());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final state = ref.watch(appBlockerNotifierProvider);
    final notifier = ref.read(appBlockerNotifierProvider.notifier);
    final blocker = ref.watch(settingsNotifierProvider.select((settings) => settings.blocker));
    final available = !ref.watch(settingsNotifierProvider.select((settings) => settings.pauseOnBackground));
    final settings = ref.read(settingsNotifierProvider.notifier);
    final apps = state.visibleApps;

    final header = [
      if (!available)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(l10n.blockerNeedsNoPause, style: textTheme.bodyMedium),
        ),
      SwitchListTile(
        key: const Key('blockerEnabled'),
        contentPadding: EdgeInsets.zero,
        title: Text(l10n.blockerBlockApps),
        subtitle: Text(l10n.blockerBlockAppsHint),
        value: blocker.blockApps,
        onChanged: !available
            ? null
            : (enabled) async {
                if (!enabled) {
                  await settings.setBlocker(blocker.copyWith(blockApps: false));
                  return;
                }
                // Play policy: explain the usage access before asking for it.
                if (!state.usageAccess && !await _discloseUsageAccess(context)) return;
                await settings.setBlocker(blocker.copyWith(blockApps: true));
                await settings.ensureNotificationPermission();
                if (!state.usageAccess) await notifier.openUsageAccessSettings();
              },
      ),
      if (available && blocker.blockApps) ...[
        _AccessTile(
          title: l10n.blockerUsageAccess,
          granted: state.usageAccess,
          onGrant: () async {
            if (await _discloseUsageAccess(context)) await notifier.openUsageAccessSettings();
          },
        ),
        _AccessTile(title: l10n.blockerOverlayAccess, hint: l10n.blockerOverlayAccessHint, granted: state.overlayAccess, onGrant: notifier.openOverlaySettings),
      ],
      SwitchListTile(
        key: const Key('blockerDnd'),
        contentPadding: EdgeInsets.zero,
        title: Text(l10n.blockerDnd),
        subtitle: Text(l10n.blockerDndHint),
        value: blocker.doNotDisturb,
        onChanged: !available
            ? null
            : (enabled) async {
                await settings.setBlocker(blocker.copyWith(doNotDisturb: enabled));
                if (enabled && !state.dndAccess) await notifier.openDndAccessSettings();
              },
      ),
      if (available && blocker.doNotDisturb) _AccessTile(title: l10n.blockerDndAccess, granted: state.dndAccess, onGrant: notifier.openDndAccessSettings),
      if (available && blocker.blockApps) ...[
        const SizedBox(height: 16),
        Text(l10n.blockerApps(blocker.blockedPackages.length), style: textTheme.titleMedium),
        const SizedBox(height: 8),
        TextField(
          key: const Key('blockerSearch'),
          controller: _search,
          onTapOutside: unfocusOnTapOutside,
          decoration: InputDecoration(labelText: l10n.blockerSearch, prefixIcon: const Icon(Icons.search), border: const OutlineInputBorder()),
          onChanged: notifier.search,
        ),
        if (state.apps == null)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (apps.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.blockerNoApps, textAlign: TextAlign.center),
          ),
      ],
    ];
    final listed = available && blocker.blockApps ? apps : const <LaunchableApp>[];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.blockerTitle)),
      body: ListView.builder(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(16),
        itemCount: header.length + listed.length,
        itemBuilder: (context, index) {
          if (index < header.length) return header[index];
          final app = listed[index - header.length];
          final icon = app.icon;
          return CheckboxListTile(
            key: Key('blockerApp-${app.packageName}'),
            contentPadding: EdgeInsets.zero,
            secondary: icon == null ? const Icon(Icons.apps, size: 40) : Image.memory(icon, width: 40, height: 40, gaplessPlayback: true, excludeFromSemantics: true),
            title: Text(app.name),
            value: blocker.blockedPackages.contains(app.packageName),
            onChanged: (selected) => settings.setAppBlocked(app.packageName, selected ?? false),
          );
        },
      ),
    );
  }
}

/// A permission of the system settings: granted, or a button to grant it.
class _AccessTile extends StatelessWidget {
  const _AccessTile({required this.title, required this.granted, required this.onGrant, this.hint});

  final String title;
  final String? hint;
  final bool granted;
  final VoidCallback onGrant;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(granted ? Icons.check_circle_outline : Icons.error_outline, color: granted ? colors.primary : colors.error),
          title: Text(title),
          subtitle: Text(granted ? l10n.blockerAccessGranted : hint ?? l10n.blockerAccessMissing),
        ),
        if (!granted)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: OutlinedButton(onPressed: onGrant, child: Text(l10n.blockerGrant)),
          ),
      ],
    );
  }
}

Future<bool> _discloseUsageAccess(BuildContext context) async {
  final l10n = context.l10n;
  final accepted = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.blockerDisclosureTitle),
      content: SingleChildScrollView(child: Text(l10n.blockerDisclosureText)),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.commonCancel)),
        FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.blockerDisclosureAccept)),
      ],
    ),
  );
  return accepted ?? false;
}
