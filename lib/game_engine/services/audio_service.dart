import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/repositories/settings_repository.dart';
import 'sound_synth.dart';

enum Sfx { pickup, snap, drop, tap, denied, complete, star }

/// Sound effects, background music and haptics, all honouring the player's
/// settings. Sounds are synthesised once (in a background isolate) and cached
/// as small WAV files in the app's cache folder.
class AudioService {
  AudioService(this.settings) {
    settings.addListener(_onSettings);
  }

  final SettingsRepository settings;
  final Map<Sfx, String> _files = {};
  final Map<Sfx, List<AudioPlayer>> _pools = {};
  final Map<Sfx, int> _next = {};
  AudioPlayer? _music;
  String? _musicFile;
  bool _ready = false;
  bool _appActive = true;

  Future<void> init() async {
    try {
      final dir = await getTemporaryDirectory();
      final folder = Directory('${dir.path}/sfx_v1');
      if (!folder.existsSync()) folder.createSync(recursive: true);
      final needed = <String>[...Sfx.values.map((s) => s.name), 'music'];
      final missing = needed.where((n) => !File('${folder.path}/$n.wav').existsSync()).toList();
      if (missing.isNotEmpty) {
        final generated = await compute(_synthAll, missing);
        for (final e in generated.entries) {
          await File('${folder.path}/${e.key}.wav').writeAsBytes(e.value, flush: true);
        }
      }
      for (final s in Sfx.values) {
        _files[s] = '${folder.path}/${s.name}.wav';
        final poolSize = s == Sfx.snap || s == Sfx.pickup || s == Sfx.tap ? 3 : 1;
        _pools[s] = [];
        for (var i = 0; i < poolSize; i++) {
          final p = AudioPlayer();
          await p.setPlayerMode(PlayerMode.lowLatency);
          await p.setReleaseMode(ReleaseMode.stop);
          await p.setSource(DeviceFileSource(_files[s]!));
          _pools[s]!.add(p);
        }
        _next[s] = 0;
      }
      _musicFile = '${folder.path}/music.wav';
      _ready = true;
      _updateMusic();
    } catch (e) {
      debugPrint('Audio init failed: $e');
    }
  }

  static Map<String, Uint8List> _synthAll(List<String> names) {
    final out = <String, Uint8List>{};
    for (final n in names) {
      out[n] = switch (n) {
        'pickup' => SoundSynth.pickup(),
        'snap' => SoundSynth.snap(),
        'drop' => SoundSynth.drop(),
        'tap' => SoundSynth.tap(),
        'denied' => SoundSynth.denied(),
        'complete' => SoundSynth.complete(),
        'star' => SoundSynth.star(),
        _ => SoundSynth.music(),
      };
    }
    return out;
  }

  void play(Sfx s, {double volume = 1}) {
    if (!_ready || !settings.sound) return;
    final pool = _pools[s];
    if (pool == null || pool.isEmpty) return;
    final i = _next[s]!;
    _next[s] = (i + 1) % pool.length;
    final p = pool[i];
    p
        .stop()
        .then((_) {
          p.setVolume(volume);
          p.resume();
        })
        .catchError((Object _) {});
  }

  void haptic(HapticLevel level) {
    if (!settings.vibration) return;
    switch (level) {
      case HapticLevel.selection:
        HapticFeedback.selectionClick();
      case HapticLevel.light:
        HapticFeedback.lightImpact();
      case HapticLevel.medium:
        HapticFeedback.mediumImpact();
      case HapticLevel.heavy:
        HapticFeedback.heavyImpact();
    }
  }

  void tap() {
    play(Sfx.tap, volume: 0.6);
    haptic(HapticLevel.selection);
  }

  // ---- music ------------------------------------------------------------------
  void setAppActive(bool active) {
    _appActive = active;
    _updateMusic();
  }

  void _onSettings() => _updateMusic();

  Future<void> _updateMusic() async {
    if (!_ready || _musicFile == null) return;
    final shouldPlay = settings.music && _appActive;
    try {
      if (shouldPlay) {
        if (_music == null) {
          _music = AudioPlayer();
          await _music!.setReleaseMode(ReleaseMode.loop);
          await _music!.setVolume(0.35);
          await _music!.play(DeviceFileSource(_musicFile!));
        } else if (_music!.state != PlayerState.playing) {
          await _music!.resume();
        }
      } else if (_music != null && _music!.state == PlayerState.playing) {
        await _music!.pause();
      }
    } catch (e) {
      debugPrint('Music error: $e');
    }
  }

  // ---- game feedback -----------------------------------------------------------
  void pickup() {
    play(Sfx.pickup, volume: 0.55);
    haptic(HapticLevel.selection);
  }

  void snap() {
    play(Sfx.snap);
    haptic(HapticLevel.light);
  }

  void drop() => play(Sfx.drop, volume: 0.6);

  void complete() {
    play(Sfx.complete);
    haptic(HapticLevel.heavy);
  }

  void denied() {
    play(Sfx.denied, volume: 0.7);
    haptic(HapticLevel.medium);
  }
}

enum HapticLevel { selection, light, medium, heavy }
