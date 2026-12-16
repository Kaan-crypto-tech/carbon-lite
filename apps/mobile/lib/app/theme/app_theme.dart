import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

ThemeData buildTheme(CarbonColors c, Brightness brightness) {
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.primary,
    onPrimary: c.onPrimary,
    primaryContainer: c.primaryContainer,
    onPrimaryContainer: c.onPrimaryContainer,
    secondary: c.primary,
    onSecondary: c.onPrimary,
    error: c.error,
    onError: c.onError,
    surface: c.surface,
    onSurface: c.text,
    onSurfaceVariant: c.muted,
    outline: c.border,
    outlineVariant: c.border,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.background,
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      foregroundColor: c.text,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface,
      indicatorColor: c.primaryContainer,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(color: c.text, fontSize: 12, fontWeight: FontWeight.w500),
      ),
      iconTheme: WidgetStatePropertyAll(IconThemeData(color: c.text)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderSide: BorderSide(color: c.border)),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: c.border),
      ),
    ),
    // Touch targets of at least 48 dp (DES-014).
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}

final lightTheme = buildTheme(CarbonColors.light, Brightness.light);
final darkTheme = buildTheme(CarbonColors.dark, Brightness.dark);
