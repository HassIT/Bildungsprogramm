import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// Gemeinsames Dialog-Gerüst für Admin-Editoren (Kurse, Events, Personen).
class EditorDialogShell extends StatelessWidget {
  const EditorDialogShell({
    super.key,
    required this.title,
    required this.children,
    required this.saving,
    required this.onSave,
    required this.formKey,
    this.error,
  });

  final String title;
  final List<Widget> children;
  final bool saving;
  final VoidCallback onSave;
  final GlobalKey<FormState> formKey;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                if (error != null) ...[
                  EditorErrorBox(message: error!),
                  const SizedBox(height: 12),
                ],
                for (final child in children) ...[
                  child,
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: saving ? null : () => Navigator.of(context).pop(false),
                      child: Text(l.cancel),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: saving ? null : onSave,
                      icon: saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save),
                      label: Text(l.save),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EditorErrorBox extends StatelessWidget {
  const EditorErrorBox({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        message,
        style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
      ),
    );
  }
}
