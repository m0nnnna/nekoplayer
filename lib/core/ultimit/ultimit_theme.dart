import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Ultimit look for NekoPlayer: glass-black panels, thin light lines, small-caps
// letter-spaced mono labels (Share Tech Mono), Michroma headings, chamfered
// corners, corner brackets and the desktop skin's accent. The token values
// mirror shell/Theme.qml in the Ultimit repo (mine / amber / silver / verdant).
class UltimitPalette {
  final String skin;
  final Color bg1, bg2, panel, solid, wash, wash2, fg, dim, dimSoft, line, lineStrong;
  final Color accent, onAccent, ok, warn, bad;
  final bool light;

  const UltimitPalette({
    required this.skin,
    required this.bg1,
    required this.bg2,
    required this.panel,
    required this.solid,
    required this.wash,
    required this.wash2,
    required this.fg,
    required this.dim,
    required this.dimSoft,
    required this.line,
    required this.lineStrong,
    required this.accent,
    required this.onAccent,
    required this.ok,
    required this.warn,
    required this.bad,
    this.light = false,
  });

  Color get accentWash => accent.withValues(alpha: light ? 0.11 : 0.13);

  static const mine = UltimitPalette(
    skin: 'mine',
    bg1: Color(0xFF050607), bg2: Color(0xFF1C2026),
    panel: Color(0xCC0D0F12), solid: Color(0xFF0D0F12),
    wash: Color(0x0DFFFFFF), wash2: Color(0x17FFFFFF),
    fg: Color(0xFFEEF1F4), dim: Color(0xFF8D949E), dimSoft: Color(0xFF626A75),
    line: Color(0x29EBF0F5), lineStrong: Color(0x7AEBF0F5),
    accent: Color(0xFFD4EBFF), onAccent: Color(0xFF07090B),
    ok: Color(0xFF8FE3B0), warn: Color(0xFFFFD98F), bad: Color(0xFFFF8A8A),
  );
  static const amber = UltimitPalette(
    skin: 'amber',
    bg1: Color(0xFFB84D05), bg2: Color(0xFFF8CF96),
    panel: Color(0xC7221105), solid: Color(0xFF221105),
    wash: Color(0x12FFDCB4), wash2: Color(0x21FFDCB4),
    fg: Color(0xFFFFF4E6), dim: Color(0xFFDCB48C), dimSoft: Color(0xFFA98560),
    line: Color(0x33FFE2C4), lineStrong: Color(0x8CFFE2C4),
    accent: Color(0xFFFFB04A), onAccent: Color(0xFF2A1404),
    ok: Color(0xFF8FE3B0), warn: Color(0xFFFFD98F), bad: Color(0xFFFF8A8A),
  );
  static const silver = UltimitPalette(
    skin: 'silver',
    bg1: Color(0xFFF6F7F9), bg2: Color(0xFFAEB5BF),
    panel: Color(0xD1F8F9FB), solid: Color(0xFFF8F9FB),
    wash: Color(0x0D141E2D), wash2: Color(0x17141E2D),
    fg: Color(0xFF14171B), dim: Color(0xFF5A626D), dimSoft: Color(0xFF8A919B),
    line: Color(0x2914181E), lineStrong: Color(0x8014181E),
    accent: Color(0xFF2C5B88), onAccent: Color(0xFFFFFFFF),
    ok: Color(0xFF1F8A52), warn: Color(0xFFA66B00), bad: Color(0xFFC0392B),
    light: true,
  );
  static const verdant = UltimitPalette(
    skin: 'verdant',
    bg1: Color(0xFF062A0C), bg2: Color(0xFF79D24F),
    panel: Color(0xC7051408), solid: Color(0xFF051408),
    wash: Color(0x0FC8FFB4), wash2: Color(0x1FC8FFB4),
    fg: Color(0xFFEFFBE9), dim: Color(0xFFA3CC95), dimSoft: Color(0xFF6F9462),
    line: Color(0x2EDCFFCD), lineStrong: Color(0x80DCFFCD),
    accent: Color(0xFFB9FF8C), onAccent: Color(0xFF082008),
    ok: Color(0xFF8FE3B0), warn: Color(0xFFFFD98F), bad: Color(0xFFFF8A8A),
  );
  static const skins = {'mine': mine, 'amber': amber, 'silver': silver, 'verdant': verdant};

  // Your own accent (Settings > Appearance in Ultimit): the text on it turns dark or
  // light by its brightness, and "bad" moves to orange when the accent is red-ish
  // (same rules as Theme.qml's _accented()).
  UltimitPalette withAccent(String? hex) {
    if (hex == null || !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(hex)) return this;
    final a = Color(int.parse('FF${hex.substring(1)}', radix: 16));
    double lin(double c) => c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
    final lum = 0.2126 * lin(a.r) + 0.7152 * lin(a.g) + 0.0722 * lin(a.b);
    final hsv = HSVColor.fromColor(a);
    final reddish = (hsv.hue <= 20 || hsv.hue >= 330) && hsv.saturation >= 0.4;
    return UltimitPalette(
      skin: skin, bg1: bg1, bg2: bg2, panel: panel, solid: solid, wash: wash, wash2: wash2,
      fg: fg, dim: dim, dimSoft: dimSoft, line: line, lineStrong: lineStrong,
      accent: a,
      onAccent: lum > 0.18 ? const Color(0xFF08090B) : const Color(0xFFFFFFFF),
      ok: ok, warn: warn,
      bad: reddish ? (light ? const Color(0xFFB35400) : const Color(0xFFFF9A52)) : bad,
      light: light,
    );
  }
}

// Fonts the Ultimit desktop installs system-wide (fontconfig finds them by name).
class UltimitFonts {
  static const display = 'Michroma';
  static const ui = 'Chakra Petch';
  static const mono = 'Share Tech Mono';
  static const fallback = ['Chakra Petch', 'Share Tech Mono', 'DejaVu Sans', 'sans-serif'];
}

/// True on an Ultimit desktop: XDG_CURRENT_DESKTOP says so, or Ultimit's shell
/// settings exist. NEKOPLAYER_THEME=neko|ultimit overrides it (developers).
bool get onUltimitDesktop {
  final forced = Platform.environment['NEKOPLAYER_THEME'];
  if (forced == 'neko') return false;
  if (forced == 'ultimit') return true;
  final desktop = Platform.environment['XDG_CURRENT_DESKTOP'] ?? '';
  return desktop.toLowerCase().contains('ultimit') || File(shellJsonPath).existsSync();
}

String get shellJsonPath {
  final cfg = Platform.environment['XDG_CONFIG_HOME'] ??
      '${Platform.environment['HOME'] ?? ''}/.config';
  return '$cfg/ultimit/shell.json';
}

/// The palette of the current Ultimit skin; follows shell.json, so changing the
/// skin or accent in Ultimit's Settings re-skins the player while it runs.
class UltimitSkinNotifier extends Notifier<UltimitPalette> {
  Timer? _timer;
  DateTime? _mtime;

  @override
  UltimitPalette build() {
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _check());
    ref.onDispose(() => _timer?.cancel());
    return _read() ?? UltimitPalette.mine;
  }

  void _check() {
    DateTime? m;
    try {
      m = File(shellJsonPath).statSync().modified;
    } catch (_) {}
    if (m == _mtime) return;
    _mtime = m;
    final p = _read();
    if (p != null) state = p;
  }

  UltimitPalette? _read() {
    try {
      final f = File(shellJsonPath);
      _mtime = f.statSync().modified;
      final o = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      final envSkin = Platform.environment['ULTIMIT_SKIN'];
      final skin = (envSkin != null && UltimitPalette.skins.containsKey(envSkin)) ? envSkin : o['skin'];
      final base = UltimitPalette.skins[skin] ?? UltimitPalette.mine;
      return base.withAccent(o['accent'] as String?);
    } catch (_) {
      return null;
    }
  }
}

final ultimitSkinProvider = NotifierProvider<UltimitSkinNotifier, UltimitPalette>(UltimitSkinNotifier.new);
