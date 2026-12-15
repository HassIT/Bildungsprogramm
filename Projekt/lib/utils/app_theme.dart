import 'package:flutter/material.dart';

/// Zentrale Material-3-Theme-Definition.
class AppTheme {
  const AppTheme._();

  static const Color seed = Color(0xFF0F766E);

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: seed);
    return _base(scheme);
  }

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    );
    return _base(scheme);
  }

  static ThemeData _base(ColorScheme scheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 2,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        indicatorColor: scheme.secondaryContainer,
      ),
    );
  }
}

/// Farbe passend zu einem Status-Wert.
Color statusColor(String status, ColorScheme scheme) {
  switch (status) {
    case 'aktiv':
    case 'geprueft':
    case 'bestaetigt':
    case 'teilgenommen':
      return Colors.green.shade600;
    case 'pausiert':
    case 'in_pruefung':
    case 'warteliste':
    case 'geschlossen':
      return Colors.orange.shade700;
    case 'abgesagt':
    case 'abgemeldet':
      return scheme.error;
    case 'entwurf':
    case 'angelegt':
      return scheme.outline;
    case 'geplant':
    case 'angemeldet':
      return scheme.primary;
    default:
      return scheme.secondary;
  }
}
