import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MascotSettings {
  final bool enabled;
  final double size;

  const MascotSettings({this.enabled = true, this.size = 130});

  static const defaults = MascotSettings();

  MascotSettings copyWith({bool? enabled, double? size}) {
    return MascotSettings(
      enabled: enabled ?? this.enabled,
      size: size ?? this.size,
    );
  }
}

class MascotNotifier extends Notifier<MascotSettings> {
  static const _enabledKey = 'mascot_enabled';
  static const _sizeKey = 'mascot_size';

  @override
  MascotSettings build() {
    _loadSaved();
    return MascotSettings.defaults;
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_enabledKey);
    final size = prefs.getDouble(_sizeKey);
    if (enabled != null || size != null) {
      state = state.copyWith(enabled: enabled, size: size);
    }
  }

  void setEnabled(bool enabled) {
    state = state.copyWith(enabled: enabled);
    SharedPreferences.getInstance().then((p) => p.setBool(_enabledKey, enabled));
  }

  void setSize(double size) {
    state = state.copyWith(size: size);
    SharedPreferences.getInstance().then((p) => p.setDouble(_sizeKey, size));
  }

  void reset() {
    state = MascotSettings.defaults;
    SharedPreferences.getInstance().then((p) {
      p.remove(_enabledKey);
      p.remove(_sizeKey);
    });
  }
}

final mascotProvider = NotifierProvider<MascotNotifier, MascotSettings>(MascotNotifier.new);
