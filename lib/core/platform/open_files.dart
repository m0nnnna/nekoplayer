import 'dart:io';
import 'package:flutter/services.dart';

/// Files handed to NekoPlayer by the desktop (double-click in a file manager,
/// `nekoplayer FILE...`). The Linux runner keeps one NekoPlayer per user and
/// forwards a second launch's files to it over this channel; files that
/// arrive before the app is listening wait in the runner until [listen] asks.
class OpenFiles {
  static const _channel = MethodChannel('nekoplayer/open');

  static Future<void> listen(void Function(List<String> paths) onOpen) async {
    if (!Platform.isLinux) return;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'open' && call.arguments is List) {
        onOpen((call.arguments as List).cast<String>());
      }
    });
    try {
      final pending = await _channel.invokeMethod<List<Object?>>('ready');
      if (pending != null && pending.isNotEmpty) onOpen(pending.cast<String>());
    } on MissingPluginException {
      // runner without the channel (other platforms)
    }
  }
}
