import 'package:flutter/material.dart';

/// Transient failure message, styled to match [ErrorBanner].
///
/// The five raw `showSnackBar` calls this replaces each built their own bare
/// SnackBar, so an action failing on a list screen looked nothing like the same
/// class of failure inside a form. These are all one-off action failures —
/// a photo upload, a delete, marking notifications read — with no natural
/// inline slot to put a banner in, so they stay transient but stop looking
/// like a different app.
void showErrorSnack(BuildContext context, String message) {
  final errorColor = Theme.of(context).colorScheme.error;

  ScaffoldMessenger.of(context)
    // Without this a queued message from a previous action can sit in front of
    // the one the user just triggered.
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(message, style: const TextStyle(color: Colors.white, fontSize: 13.5))),
          ],
        ),
        backgroundColor: errorColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4),
      ),
    );
}
