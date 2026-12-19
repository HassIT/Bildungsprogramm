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


/// Sprachflagge, die – wenn [onTap] gesetzt ist – per Tippen die
/// Import-Sprache ändert.
class EditableLanguageFlag extends StatelessWidget {
  const EditableLanguageFlag({
    super.key,
    required this.code,
    this.onTap,
    this.width,
  });

  final String code;
  final VoidCallback? onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final flag = LanguageFlag(code: code, width: width ?? 24);
    if (onTap == null) return flag;
    return Tooltip(
      message: l10n.youtube_changeLanguage,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: flag,
        ),
      ),
    );
  }
}


/// Fragt bei mehreren zugeordneten Beiträgen nach, ob diese ebenfalls auf die
/// neue Import-Sprache gesetzt werden sollen.
/// Rückgabe: `true` = alle Beiträge, `false` = nur Kanal, `null` = abgebrochen.
Future<bool?> showUpdateAssignedEntriesDialog(
  BuildContext context, {
  required int count,
  required String language,
}) {
  final languageName = LocaleProvider.languageNames[language] ?? language;
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.youtube_updateAssignedTitle),
      content: Text(l10n.youtube_updateAssignedMessage('$count', languageName)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.youtube_onlyChannel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.youtube_allEntries),
        ),
      ],
    ),
  );
}
