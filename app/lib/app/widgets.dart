import 'package:flutter/material.dart';

/// Scrollable page content, centred and width-limited so it reads well on
/// both phones and desktop browsers.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Shows [message] in the error colour, or nothing when it is null.
class ErrorText extends StatelessWidget {
  const ErrorText(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final errorMessage = message;
    if (errorMessage == null) return const SizedBox.shrink();

    final errorColor = Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(errorMessage, style: TextStyle(color: errorColor)),
    );
  }
}

/// Shows a spinner inside a button while [busy].
class BusyLabel extends StatelessWidget {
  const BusyLabel({super.key, required this.busy, required this.label});

  final bool busy;
  final String label;

  @override
  Widget build(BuildContext context) {
    if (!busy) return Text(label);

    return const SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(strokeWidth: 2),
    );
  }
}

/// Asks the user to confirm an action. Returns true only if they pressed
/// the confirm button.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final colorScheme = Theme.of(context).colorScheme;
  final confirmButtonStyle = destructive
      ? TextButton.styleFrom(foregroundColor: colorScheme.error)
      : null;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: confirmButtonStyle,
          child: Text(confirmLabel),
        ),
      ],
    ),
  );

  // Null when the dialog was dismissed without pressing a button.
  return confirmed ?? false;
}
