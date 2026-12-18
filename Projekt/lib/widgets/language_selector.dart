import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../services/content_language_provider.dart';
import '../services/locale_provider.dart';

/// Zeichnet eine kleine Landesflagge unabhängig von Emoji-Unterstützung.
class LanguageFlag extends StatelessWidget {
  const LanguageFlag({
    super.key,
    required this.code,
    this.width = 24,
  });

  final String code;
  final double width;

  @override
  Widget build(BuildContext context) {
    final height = width * 2 / 3;
    return Semantics(
      label: LocaleProvider.languageNames[code],
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2.5),
        child: CustomPaint(
          size: Size(width, height),
          painter: _FlagPainter(code),
        ),
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  const _FlagPainter(this.code);

  final String code;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    void fill(Color color, Rect r) {
      canvas.drawRect(r, Paint()..color = color);
    }

    switch (code) {
      case 'de':
        fill(const Color(0xFF000000), Rect.fromLTWH(0, 0, w, h / 3));
        fill(const Color(0xFFDD0000), Rect.fromLTWH(0, h / 3, w, h / 3));
        fill(const Color(0xFFFFCE00), Rect.fromLTWH(0, h * 2 / 3, w, h / 3));
        break;
      case 'es':
        fill(const Color(0xFFAA151B), Rect.fromLTWH(0, 0, w, h / 4));
        fill(const Color(0xFFF1BF00), Rect.fromLTWH(0, h / 4, w, h / 2));
        fill(const Color(0xFFAA151B), Rect.fromLTWH(0, h * 3 / 4, w, h / 4));
        break;
      case 'pl':
        fill(Colors.white, Rect.fromLTWH(0, 0, w, h / 2));
        fill(const Color(0xFFDC143C), Rect.fromLTWH(0, h / 2, w, h / 2));
        break;
      case 'fr':
        fill(const Color(0xFF0055A4), Rect.fromLTWH(0, 0, w / 3, h));
        fill(Colors.white, Rect.fromLTWH(w / 3, 0, w / 3, h));
        fill(const Color(0xFFEF4135), Rect.fromLTWH(w * 2 / 3, 0, w / 3, h));
        break;
      case 'en':
      default:
        // Vereinfachter Union Jack (Großbritannien / Englisch).
        fill(const Color(0xFF012169), rect);
        final white = Paint()
          ..color = Colors.white
          ..strokeWidth = h * 0.28
          ..style = PaintingStyle.stroke;
        final red = Paint()
          ..color = const Color(0xFFC8102E)
          ..strokeWidth = h * 0.12
          ..style = PaintingStyle.stroke;
        canvas.drawLine(Offset(0, 0), Offset(w, h), white);
        canvas.drawLine(Offset(w, 0), Offset(0, h), white);
        canvas.drawLine(Offset(0, 0), Offset(w, h), red);
        canvas.drawLine(Offset(w, 0), Offset(0, h), red);
        final whiteCross = Paint()
          ..color = Colors.white
          ..strokeWidth = h * 0.42
          ..style = PaintingStyle.stroke;
        final redCross = Paint()
          ..color = const Color(0xFFC8102E)
          ..strokeWidth = h * 0.24
          ..style = PaintingStyle.stroke;
        canvas.drawLine(Offset(w / 2, 0), Offset(w / 2, h), whiteCross);
        canvas.drawLine(Offset(0, h / 2), Offset(w, h / 2), whiteCross);
        canvas.drawLine(Offset(w / 2, 0), Offset(w / 2, h), redCross);
        canvas.drawLine(Offset(0, h / 2), Offset(w, h / 2), redCross);
        break;
    }

    canvas.drawRect(
      rect.deflate(0.3),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6,
    );
  }

  @override
  bool shouldRepaint(covariant _FlagPainter oldDelegate) =>
      oldDelegate.code != code;
}

/// Umschalter für Deutsch, English, Español, Polski und Français.
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key, this.compact = false});

  final bool compact;

  Widget _label(String code) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LanguageFlag(code: code),
        const SizedBox(width: 8),
        Text(LocaleProvider.languageNames[code] ?? code),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final provider = context.watch<LocaleProvider>();
    final locale = provider.locale;
    final items = [
      for (final entry in LocaleProvider.supportedLocales)
        DropdownMenuItem<String>(
          value: entry.languageCode,
          child: _label(entry.languageCode),
        ),
    ];

    if (compact) {
      return PopupMenuButton<String>(
        tooltip: l.language,
        icon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            LanguageFlag(code: locale.languageCode),
            const Icon(Icons.arrow_drop_down, size: 18),
          ],
        ),
        initialValue: locale.languageCode,
        onSelected: (code) =>
            context.read<LocaleProvider>().setLocale(Locale(code)),
        itemBuilder: (context) => [
          for (final entry in LocaleProvider.supportedLocales)
            PopupMenuItem(
              value: entry.languageCode,
              child: _label(entry.languageCode),
            ),
        ],
      );
    }
    return DropdownButtonFormField<String>(
      initialValue: locale.languageCode,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: l.profile_languageLabel,
        prefixIcon: const Icon(Icons.translate),
      ),
      items: items,
      onChanged: (code) {
        if (code != null) {
          context.read<LocaleProvider>().setLocale(Locale(code));
        }
      },
    );
  }
}

/// Sprachauswahl für Videos und Inhalte (unabhängig von der UI-Sprache).
class ContentLanguageSelector extends StatelessWidget {
  const ContentLanguageSelector({super.key, this.compact = false});

  final bool compact;

  Widget _label(String code) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LanguageFlag(code: code),
        const SizedBox(width: 8),
        Text(LocaleProvider.languageNames[code] ?? code),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final provider = context.watch<ContentLanguageProvider>();
    final code = provider.languageCode;
    if (compact) {
      return PopupMenuButton<String>(
        tooltip: l.contentLanguage_filterLabel,
        icon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            LanguageFlag(code: code),
            const Icon(Icons.arrow_drop_down, size: 18),
          ],
        ),
        initialValue: code,
        onSelected: (value) =>
            context.read<ContentLanguageProvider>().setLanguageCode(value),
        itemBuilder: (context) => [
          for (final entry in ContentLanguageProvider.supportedCodes)
            PopupMenuItem(
              value: entry,
              child: _label(entry),
            ),
        ],
      );
    }
    return DropdownButtonFormField<String>(
      initialValue: code,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: l.contentLanguage_filterLabel,
        prefixIcon: const Icon(Icons.translate),
      ),
      items: [
        for (final entry in ContentLanguageProvider.supportedCodes)
          DropdownMenuItem<String>(
            value: entry,
            child: _label(entry),
          ),
      ],
      onChanged: (value) {
        if (value != null) {
          context.read<ContentLanguageProvider>().setLanguageCode(value);
        }
      },
    );
  }
}
