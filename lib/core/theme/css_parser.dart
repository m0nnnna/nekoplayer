import 'package:csslib/parser.dart' as css_parser;
import 'package:csslib/visitor.dart' as css;
import 'package:flutter/material.dart';
import '../../models/neko_skin.dart';

// Parses a supported subset of CSS and maps it to NekoSkin.
// Supports :root custom properties (--var) and named class selectors.
class NekoCSSSkinParser {
  static NekoSkin parse(String cssText, {NekoSkin base = NekoSkin.defaultNeko}) {
    final errors = <css_parser.Message>[];
    final stylesheet = css_parser.parse(cssText, errors: errors);

    final vars = <String, String>{};
    final classProps = <String, Map<String, String>>{};

    for (final node in stylesheet.topLevels) {
      if (node is css.RuleSet) {
        final selector = node.selectorGroup?.span?.text?.trim() ?? '';
        final props = <String, String>{};
        for (final decl in node.declarationGroup.declarations) {
          if (decl is css.Declaration) {
            final prop = decl.property ?? '';
            final val = decl.expression?.span?.text?.trim() ?? '';
            props[prop] = val;
          }
        }
        if (selector == ':root') {
          vars.addAll(props);
        } else {
          classProps[selector] = props;
        }
      }
    }

    String resolve(String val) {
      final v = val.trim();
      if (v.startsWith('var(') && v.endsWith(')')) {
        final key = v.substring(4, v.length - 1).trim();
        return vars[key] ?? v;
      }
      return v;
    }

    Color? colorFrom(String? raw) {
      if (raw == null) return null;
      final v = resolve(raw).trim();
      if (v.startsWith('#')) return _hexColor(v);
      if (v.startsWith('rgb')) return _rgbColor(v);
      return null;
    }

    double? radiusFrom(String? raw) {
      if (raw == null) return null;
      final v = resolve(raw).replaceAll('px', '').replaceAll('em', '').trim();
      return double.tryParse(v);
    }

    String? fontFrom(String? raw) {
      if (raw == null) return null;
      return resolve(raw).replaceAll("'", '').replaceAll('"', '').split(',').first.trim();
    }

    final bg = colorFrom(vars['--bg'] ?? vars['--background']) ??
        colorFrom(classProps['.player-bg']?['background']) ??
        base.background;
    final surface = colorFrom(vars['--surface']) ?? base.surface;
    final accent = colorFrom(vars['--accent'] ?? vars['--primary']) ??
        colorFrom(classProps['.accent']?['color']) ??
        base.accent;
    final textPrimary = colorFrom(vars['--text'] ?? vars['--text-primary']) ?? base.textPrimary;
    final textSecondary = colorFrom(vars['--text-secondary']) ?? base.textSecondary;
    final progressFill = colorFrom(vars['--progress']) ??
        colorFrom(classProps['.progress-bar']?['background']) ??
        base.progressFill;
    final progressTrack = colorFrom(vars['--progress-track']) ?? base.progressTrack;
    final radius = radiusFrom(vars['--border-radius']) ?? base.borderRadius;
    final font = fontFrom(vars['--font'] ?? vars['--font-family']) ?? base.fontFamily;

    return base.copyWith(
      background: bg,
      surface: surface,
      accent: accent,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      progressFill: progressFill,
      progressTrack: progressTrack,
      borderRadius: radius,
      fontFamily: font,
    );
  }

  static Color _hexColor(String hex) {
    var h = hex.replaceAll('#', '');
    if (h.length == 3) h = h.split('').map((c) => '$c$c').join();
    if (h.length == 6) h = 'FF$h';
    return Color(int.parse(h, radix: 16));
  }

  static Color _rgbColor(String rgb) {
    final nums = RegExp(r'\d+').allMatches(rgb).map((m) => int.parse(m.group(0)!)).toList();
    if (nums.length >= 3) return Color.fromARGB(255, nums[0], nums[1], nums[2]);
    return Colors.pink;
  }
}
