import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NekoSkin {
  final String name;
  final Color background;
  final Color surface;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;
  final Color progressTrack;
  final Color progressFill;
  final double borderRadius;
  final String fontFamily;

  const NekoSkin({
    required this.name,
    required this.background,
    required this.surface,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
    required this.progressTrack,
    required this.progressFill,
    required this.borderRadius,
    required this.fontFamily,
  });

  static const NekoSkin defaultNeko = NekoSkin(
    name: 'Default Neko',
    background: Color(0xFF0D0D1A),
    surface: Color(0xFF1A1A2E),
    accent: Color(0xFFFF69B4),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFAAAAAA),
    progressTrack: Color(0xFF2A2A3E),
    progressFill: Color(0xFFFF69B4),
    borderRadius: 0,
    fontFamily: 'VT323',
  );

  TextTheme _textTheme() {
    try {
      final base = switch (fontFamily) {
        'VT323' => GoogleFonts.vt323TextTheme(),
        'PressStart2P' || 'Press Start 2P' => GoogleFonts.pressStart2pTextTheme(),
        'Courier New' || 'monospace' => GoogleFonts.sourceCodeProTextTheme(),
        _ => GoogleFonts.getTextTheme(fontFamily),
      };
      return base.apply(bodyColor: textPrimary, displayColor: textPrimary);
    } catch (_) {
      return TextTheme(
        bodyLarge: TextStyle(color: textPrimary),
        bodyMedium: TextStyle(color: textPrimary),
        bodySmall: TextStyle(color: textSecondary),
      );
    }
  }

  ThemeData toFlutterTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.dark(
        primary: accent,
        surface: surface,
        onPrimary: background,
        onSurface: textPrimary,
      ),
      textTheme: _textTheme(),
    );
  }

  NekoSkin copyWith({
    Color? background,
    Color? surface,
    Color? accent,
    Color? textPrimary,
    Color? textSecondary,
    Color? progressTrack,
    Color? progressFill,
    double? borderRadius,
    String? fontFamily,
    String? name,
  }) {
    return NekoSkin(
      name: name ?? this.name,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      accent: accent ?? this.accent,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      progressTrack: progressTrack ?? this.progressTrack,
      progressFill: progressFill ?? this.progressFill,
      borderRadius: borderRadius ?? this.borderRadius,
      fontFamily: fontFamily ?? this.fontFamily,
    );
  }
}
