import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/content_language_provider.dart';
import '../services/locale_provider.dart';
import 'language_selector.dart';

/// Dialog zum Ändern der Import-Sprache eines importierten YouTube-Kanals.
Future<String?> showImportLanguageDialog(
  BuildContext context, {
  required String currentLanguage,
}) {
  final supported = ContentLanguageProvider.supportedCodes;
  var selected = supported.contains(currentLanguage) ? currentLanguage : 'de';

  return showDialog<String>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: Text(l10n.youtube_changeLanguage),
        content: DropdownButtonFormField<String>(
          key: ValueKey('edit-youtube-language-$selected'),
          initialValue: selected,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.youtube_importLanguageLabel,
            prefixIcon: Icon(Icons.translate),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          items: [
            for (final code in supported)
              DropdownMenuItem<String>(
                value: code,
                child: Row(
                  children: [
                    LanguageFlag(code: code),
                    SizedBox(width: 8),
                    Text(LocaleProvider.languageNames[code] ?? code),
                  ],
                ),
              ),
          ],
          onChanged: (value) {
            if (value != null) {
              setDialogState(() => selected = value);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(selected),
            child: Text(l10n.save),
          ),
        ],
      ),
    ),
  );
}
