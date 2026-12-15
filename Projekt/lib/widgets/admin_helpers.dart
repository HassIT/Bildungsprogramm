import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/auth_provider.dart';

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
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Löschen bestätigen'),
      content: Text('Soll „$label“ wirklich gelöscht werden?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Abbrechen'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Löschen'),
        ),
      ],
    ),
  );
  return result ?? false;
}
