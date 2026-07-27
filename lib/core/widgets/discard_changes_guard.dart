import 'package:flutter/material.dart';

/// Confirms before backing out of a screen with unsaved input.
///
/// An order can hold quantities for a dozen products by the time a rep is
/// done, and nothing used to stand between that and the back gesture.
///
/// [isDirty] is a callback rather than a plain bool on purpose: typing into a
/// [TextEditingController] doesn't rebuild the screen, so a value read at build
/// time is already stale by the time the gesture arrives. For the same reason
/// `canPop` stays false and a clean screen is popped manually below.
class DiscardChangesGuard extends StatelessWidget {
  const DiscardChangesGuard({
    super.key,
    required this.isDirty,
    required this.child,
    this.title = 'Discard this order?',
    this.message = "What you've entered won't be saved.",
  });

  final ValueGetter<bool> isDirty;
  final Widget child;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (!isDirty()) {
          navigator.pop();
          return;
        }
        if (await _confirm(context)) navigator.pop();
      },
      child: child,
    );
  }

  Future<bool> _confirm(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
