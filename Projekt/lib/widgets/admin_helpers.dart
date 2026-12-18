import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/auth_provider.dart';
import '../l10n/l10n.dart';

/// Prüft, ob der angemeldete Benutzer die Rolle "admin" hat.
bool isCurrentUserAdmin(BuildContext context) {
  return context.read<AuthProvider>().user?.role == 'admin';
}

/// Darf der angemeldete Benutzer den Kurs verwalten (Erfasser oder Admin)?
bool canManageCourse(BuildContext context, Course course) {
  final user = context.read<AuthProvider>().user;
  if (user == null) return false;
  if (user.role == 'admin') return true;
  return course.createdBy != null && '${course.createdBy}' == user.id;
}

/// Fragt eine Löschbestätigung ab.
Future<bool> confirmDelete(BuildContext context, String label) async {
  final l = context.l10n;
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l.confirmDeleteTitle),
      content: Text(l.confirmDeleteMessage('${label}')),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l.cancel),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          icon: const Icon(Icons.delete_outline),
          label: Text(l.delete),
        ),
      ],
    ),
  );
  return result ?? false;
}
