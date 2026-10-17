import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../providers/mascot_provider.dart';
import '../../core/ultimit/ultimit_theme.dart';
import '../../providers/look_provider.dart';
import '../../providers/skin_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String? _statusMsg;

  Future<void> _loadCSS() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['css'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    String cssText;
    if (file.bytes != null) {
      cssText = String.fromCharCodes(file.bytes!);
    } else if (file.path != null) {
      cssText = await File(file.path!).readAsString();
    } else {
      return;
    }

    ref.read(skinProvider.notifier).applyCSS(cssText);
    setState(() => _statusMsg = 'Skin loaded: ${file.name}');
  }

  @override
  Widget build(BuildContext context) {
    final skin = ref.watch(skinProvider);
    final mascot = ref.watch(mascotProvider);
    final mascotNotifier = ref.read(mascotProvider.notifier);

    return Scaffold(
      backgroundColor: skin.background,
      appBar: AppBar(
        backgroundColor: skin.surface,
        title: Text('★ SKINS ★', style: TextStyle(color: skin.accent, fontFamily: skin.fontFamily, letterSpacing: 2, fontSize: 16)),
        iconTheme: IconThemeData(color: skin.accent),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('MASCOT', style: TextStyle(color: skin.accent, fontFamily: skin.fontFamily, fontSize: 14, letterSpacing: 2)),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('Show neko mascot', style: TextStyle(color: skin.textSecondary, fontFamily: skin.fontFamily, fontSize: 12)),
                const Spacer(),
                Switch(
                  value: mascot.enabled,
                  activeThumbColor: skin.accent,
                  onChanged: mascotNotifier.setEnabled,
                ),
              ],
            ),
            if (mascot.enabled) ...[
              Row(
                children: [
                  Text('Size', style: TextStyle(color: skin.textSecondary, fontFamily: skin.fontFamily, fontSize: 12)),
                  Expanded(
                    child: SliderTheme(
                      data: SliderThemeData(activeTrackColor: skin.accent, thumbColor: skin.accent, inactiveTrackColor: skin.progressTrack),
                      child: Slider(
                        value: mascot.size,
                        min: 60,
                        max: 220,
                        onChanged: mascotNotifier.setSize,
                      ),
                    ),
                  ),
                  Text('${mascot.size.round()}px', style: TextStyle(color: skin.textSecondary, fontFamily: skin.fontFamily, fontSize: 11)),
                ],
              ),
            ],
            const SizedBox(height: 32),
            Text('CUSTOM CSS SKIN', style: TextStyle(color: skin.accent, fontFamily: skin.fontFamily, fontSize: 14, letterSpacing: 2)),
            const SizedBox(height: 8),
            Text(
              'Upload a .css file to restyle the player.\n'
              'Supported: --bg, --surface, --accent, --text,\n'
              '--text-secondary, --progress, --progress-track,\n'
              '--border-radius, --font',
              style: TextStyle(color: skin.textSecondary, fontFamily: skin.fontFamily, fontSize: 11),
            ),
            const SizedBox(height: 20),
            _RetroActionButton(label: 'LOAD CSS FILE', skin: skin, onPressed: _loadCSS),
            const SizedBox(height: 12),
            _RetroActionButton(
              label: 'RESET TO DEFAULT',
              skin: skin,
              onPressed: () {
                ref.read(skinProvider.notifier).reset();
                setState(() => _statusMsg = 'Reset to default Neko skin');
              },
            ),
            if (_statusMsg != null) ...[
              const SizedBox(height: 20),
              Text('> $_statusMsg', style: TextStyle(color: skin.accent, fontFamily: skin.fontFamily, fontSize: 12)),
            ],
            if (onUltimitDesktop) ...[
              const SizedBox(height: 12),
              _RetroActionButton(
                label: 'USE ULTIMIT LOOK',
                skin: skin,
                onPressed: () {
                  ref.read(lookProvider.notifier).set('auto');
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
              ),
            ],
            const SizedBox(height: 32),
            Text('CURRENT SKIN', style: TextStyle(color: skin.accent, fontFamily: skin.fontFamily, fontSize: 14, letterSpacing: 2)),
            const SizedBox(height: 12),
            _SkinPreview(skin: skin),
          ],
        ),
      ),
    );
  }
}

class _RetroActionButton extends StatelessWidget {
  final String label;
  final dynamic skin;
  final VoidCallback onPressed;

  const _RetroActionButton({required this.label, required this.skin, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: skin.surface,
          border: Border.all(color: skin.accent, width: 1),
        ),
        child: Text(label, style: TextStyle(color: skin.accent, fontFamily: skin.fontFamily, fontSize: 13, letterSpacing: 1)),
      ),
    );
  }
}

class _SkinPreview extends StatelessWidget {
  final dynamic skin;
  const _SkinPreview({required this.skin});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: skin.surface,
        border: Border.all(color: (skin.accent as Color).withOpacity(0.5), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ColorRow('Background', skin.background),
          _ColorRow('Surface', skin.surface),
          _ColorRow('Accent', skin.accent),
          _ColorRow('Text', skin.textPrimary),
          _ColorRow('Progress', skin.progressFill),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Font: ${skin.fontFamily}  |  Radius: ${(skin.borderRadius as double).toInt()}px',
              style: TextStyle(color: skin.textSecondary, fontFamily: skin.fontFamily as String, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorRow extends StatelessWidget {
  final String label;
  final Color color;
  const _ColorRow(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(width: 16, height: 16, color: color, margin: const EdgeInsets.only(right: 10)),
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
          const Spacer(),
          Text(
            '#${color.value.toRadixString(16).substring(2).toUpperCase()}',
            style: const TextStyle(color: Colors.white38, fontSize: 10, fontFamily: 'monospace'),
          ),
        ],
      ),
    );
  }
}
