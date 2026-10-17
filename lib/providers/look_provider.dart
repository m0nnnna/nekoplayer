import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/ultimit/ultimit_theme.dart';

/// Which look the player uses: 'auto' (Ultimit on an Ultimit desktop, the
/// classic neko look elsewhere), 'ultimit' or 'neko'.
class LookNotifier extends Notifier<String> {
  static const _key = 'look';

  @override
  String build() {
    SharedPreferences.getInstance().then((p) {
      final v = p.getString(_key);
      if (v != null) state = v;
    });
    return 'auto';
  }

  void set(String look) {
    state = look;
    SharedPreferences.getInstance().then((p) => p.setString(_key, look));
  }
}

final lookProvider = NotifierProvider<LookNotifier, String>(LookNotifier.new);

final useUltimitLookProvider = Provider<bool>((ref) {
  final look = ref.watch(lookProvider);
  return look == 'ultimit' || (look == 'auto' && onUltimitDesktop);
});
