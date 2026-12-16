import 'dart:ui';

/// Provisional colour tokens (DES-002). The final identity is a separate design
/// task; these values only have to be readable. Contrast is checked in tests.
class CarbonColors {
  const CarbonColors({
    required this.background,
    required this.surface,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.text,
    required this.muted,
    required this.border,
    required this.error,
    required this.onError,
    required this.success,
    required this.warning,
    required this.info,
  });

  final Color background;
  final Color surface;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color text;
  final Color muted;
  final Color border;
  final Color error;
  final Color onError;
  final Color success;
  final Color warning;
  final Color info;

  static const light = CarbonColors(
    background: Color(0xFFF5F4EF),
    surface: Color(0xFFFFFFFF),
    primary: Color(0xFF205C40),
    onPrimary: Color(0xFFF5F4EF),
    primaryContainer: Color(0xFFD5E8DC),
    onPrimaryContainer: Color(0xFF123824),
    text: Color(0xFF252A28),
    muted: Color(0xFF565E5A),
    border: Color(0xFF7A8580),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    success: Color(0xFF1E6B3A),
    warning: Color(0xFF8A5A00),
    info: Color(0xFF1F5E8A),
  );

  static const dark = CarbonColors(
    background: Color(0xFF161A18),
    surface: Color(0xFF202522),
    primary: Color(0xFF8FD1A9),
    onPrimary: Color(0xFF0C2418),
    primaryContainer: Color(0xFF2C4A3A),
    onPrimaryContainer: Color(0xFFD5E8DC),
    text: Color(0xFFECEBE4),
    muted: Color(0xFFB4BBB6),
    border: Color(0xFF7B8580),
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    success: Color(0xFF8FD1A9),
    warning: Color(0xFFE6BE6A),
    info: Color(0xFF9CCBEA),
  );
}
