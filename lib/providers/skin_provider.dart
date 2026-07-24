import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/neko_skin.dart';
import '../core/theme/css_parser.dart';

class SkinNotifier extends Notifier<NekoSkin> {
  static const _prefKey = 'saved_css';

  @override
  NekoSkin build() {
    _loadSaved();
    return NekoSkin.defaultNeko;
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final css = prefs.getString(_prefKey);
    if (css != null && css.isNotEmpty) {
      state = NekoCSSSkinParser.parse(css);
    }
  }

  void applyCSS(String cssText) {
    final skin = NekoCSSSkinParser.parse(cssText);
    state = skin;
    SharedPreferences.getInstance().then((p) => p.setString(_prefKey, cssText));
  }

  void reset() {
    state = NekoSkin.defaultNeko;
    SharedPreferences.getInstance().then((p) => p.remove(_prefKey));
  }
}

final skinProvider = NotifierProvider<SkinNotifier, NekoSkin>(SkinNotifier.new);
