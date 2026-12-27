import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focused_task/core/l10n/l10n.dart';
import 'package:focused_task/core/platform/desktop.dart';

/// Keyboard shortcuts of focus mode (#29), on desktop only: Space pause/resume, Ctrl/Cmd+Enter complete, S skip,
/// Esc exit (with confirmation), ? help. A callback that is `null` is not available at the moment.
///
/// Typing in a text field and using a focused control with Space keep working.
class FocusShortcuts extends StatefulWidget {
  const FocusShortcuts({super.key, required this.child, this.onPauseResume, this.onComplete, this.onSkip, this.onExit, this.hasHelp = true});

  final Widget child;
  final VoidCallback? onPauseResume;
  final VoidCallback? onComplete;
  final VoidCallback? onSkip;
  final VoidCallback? onExit;

  /// Whether there is room for the list of shortcuts (the mini timer has none).
  final bool hasHelp;

  @override
  State<FocusShortcuts> createState() => _FocusShortcutsState();
}

class _FocusShortcutsState extends State<FocusShortcuts> {
  final _node = FocusScopeNode(debugLabel: 'FocusShortcuts');

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  bool get _isTyping => FocusManager.instance.primaryFocus?.context?.findAncestorStateOfType<EditableTextState>() != null;

  /// Esc first leaves a text field, then focus mode.
  void _escape() {
    if (_isTyping) {
      FocusManager.instance.primaryFocus?.unfocus();
    } else {
      widget.onExit?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!isDesktop) return widget.child;

    bool notTyping() => !_isTyping;
    // Space belongs to a button or checkbox that has the keyboard focus.
    bool nothingFocused() => _node.hasPrimaryFocus;
    final complete = widget.onComplete;

    return CallbackShortcuts(
      bindings: {
        _When(const SingleActivator(LogicalKeyboardKey.space, includeRepeats: false), nothingFocused): ?widget.onPauseResume,
        if (complete != null)
          for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.numpadEnter]) ...{
            SingleActivator(key, control: true, includeRepeats: false): complete,
            SingleActivator(key, meta: true, includeRepeats: false): complete,
          },
        _When(const SingleActivator(LogicalKeyboardKey.keyS, includeRepeats: false), notTyping): ?widget.onSkip,
        if (widget.onExit != null) const SingleActivator(LogicalKeyboardKey.escape, includeRepeats: false): _escape,
        if (widget.hasHelp) _When(const CharacterActivator('?', includeRepeats: false), notTyping): () => showShortcutsDialog(context),
      },
      // A scope of its own: leaving a text field gives the focus back to it, so the shortcuts keep working.
      child: FocusScope(node: _node, autofocus: true, child: widget.child),
    );
  }
}

/// [inner], but only while [condition] holds; otherwise the key goes on to whoever else wants it.
class _When with Diagnosticable implements ShortcutActivator {
  const _When(this.inner, this.condition);

  final ShortcutActivator inner;
  final bool Function() condition;

  @override
  Iterable<LogicalKeyboardKey>? get triggers => inner.triggers;

  @override
  bool accepts(KeyEvent event, HardwareKeyboard state) => condition() && inner.accepts(event, state);

  @override
  String debugDescribeKeys() => inner.debugDescribeKeys();
}

/// Asks before the Esc key leaves focus mode. Tracked time is saved either way.
Future<bool> confirmExitFocus(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      return AlertDialog(
        title: Text(l10n.focusExitConfirmTitle),
        content: Text(l10n.focusExitConfirmMessage),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(autofocus: true, onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.focusExit)),
        ],
      );
    },
  );
  return confirmed ?? false;
}

/// Lists the shortcuts of focus mode.
Future<void> showShortcutsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      final shortcuts = [
        (l10n.focusKeySpace, l10n.focusShortcutPauseResume),
        (defaultTargetPlatform == TargetPlatform.macOS ? l10n.focusKeyCommandEnter : l10n.focusKeyControlEnter, l10n.focusCompleteTask),
        ('S', l10n.focusShortcutSkip),
        (l10n.focusKeyEscape, l10n.focusExit),
        ('?', l10n.focusShortcutHelp),
      ];
      return AlertDialog(
        title: Text(l10n.focusShortcutsTitle),
        content: SingleChildScrollView(
          child: Table(
            columnWidths: const {0: IntrinsicColumnWidth(), 1: FlexColumnWidth()},
            children: [
              for (final (keys, description) in shortcuts)
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 6, 24, 6),
                      child: Text(keys, style: Theme.of(context).textTheme.labelLarge),
                    ),
                    Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(description)),
                  ],
                ),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(MaterialLocalizations.of(context).closeButtonLabel))],
      );
    },
  );
}
