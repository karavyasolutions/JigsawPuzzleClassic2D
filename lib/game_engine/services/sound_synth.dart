import 'dart:math' as math;
import 'dart:typed_data';

/// Original sound effects and music, synthesised in Dart as 16-bit mono WAV
/// files. Nothing is licensed from third parties.
class SoundSynth {
  static const int rate = 22050;

  static Uint8List wav(Float64List samples) {
    final n = samples.length;
    final data = ByteData(44 + n * 2);
    void str(int o, String s) {
      for (var i = 0; i < s.length; i++) {
        data.setUint8(o + i, s.codeUnitAt(i));
      }
    }

    str(0, 'RIFF');
    data.setUint32(4, 36 + n * 2, Endian.little);
    str(8, 'WAVE');
    str(12, 'fmt ');
    data.setUint32(16, 16, Endian.little);
    data.setUint16(20, 1, Endian.little);
    data.setUint16(22, 1, Endian.little);
    data.setUint32(24, rate, Endian.little);
    data.setUint32(28, rate * 2, Endian.little);
    data.setUint16(32, 2, Endian.little);
    data.setUint16(34, 16, Endian.little);
    str(36, 'data');
    data.setUint32(40, n * 2, Endian.little);
    for (var i = 0; i < n; i++) {
      final v = (samples[i].clamp(-1.0, 1.0) * 32000).round();
      data.setInt16(44 + i * 2, v, Endian.little);
    }
    return data.buffer.asUint8List();
  }

  static Float64List _buf(double seconds) => Float64List((seconds * rate).round());

  static double _freq(int midi) => 440 * math.pow(2, (midi - 69) / 12).toDouble();

  /// Soft bell tone added into [out] at [start] seconds.
  static void _bell(Float64List out, double start, double f, double dur, double amp, {double decay = 5}) {
    final s0 = (start * rate).round();
    final len = (dur * rate).round();
    for (var i = 0; i < len && s0 + i < out.length; i++) {
      final t = i / rate;
      final attack = math.min(1.0, t / 0.008);
      final env = attack * math.exp(-t * decay);
      final v =
          math.sin(2 * math.pi * f * t) +
          0.35 * math.sin(2 * math.pi * f * 2 * t) * math.exp(-t * 3) +
          0.12 * math.sin(2 * math.pi * f * 3.01 * t) * math.exp(-t * 6);
      out[s0 + i] += v * env * amp;
    }
  }

  /// Soft "pick up" swoosh-blip.
  static Uint8List pickup() {
    final b = _buf(0.12);
    for (var i = 0; i < b.length; i++) {
      final t = i / rate;
      final f = 520 + 900 * t / 0.12;
      final env = math.sin(math.pi * t / 0.12);
      b[i] = math.sin(2 * math.pi * f * t) * env * 0.35;
    }
    return wav(b);
  }

  /// Wooden "click" when a piece locks.
  static Uint8List snap() {
    final b = _buf(0.22);
    final rnd = math.Random(7);
    for (var i = 0; i < b.length; i++) {
      final t = i / rate;
      final click = (rnd.nextDouble() * 2 - 1) * math.exp(-t * 180) * 0.6;
      final body =
          math.sin(2 * math.pi * 880 * t) * math.exp(-t * 30) * 0.45 +
          math.sin(2 * math.pi * 1320 * t) * math.exp(-t * 40) * 0.25;
      b[i] = click + body;
    }
    return wav(b);
  }

  /// Gentle thud for a piece that does not fit.
  static Uint8List drop() {
    final b = _buf(0.14);
    for (var i = 0; i < b.length; i++) {
      final t = i / rate;
      b[i] = math.sin(2 * math.pi * (220 - 300 * t) * t) * math.exp(-t * 28) * 0.5;
    }
    return wav(b);
  }

  /// UI button tap.
  static Uint8List tap() {
    final b = _buf(0.08);
    for (var i = 0; i < b.length; i++) {
      final t = i / rate;
      b[i] = math.sin(2 * math.pi * 1046 * t) * math.exp(-t * 55) * 0.35;
    }
    return wav(b);
  }

  /// Soft "nope".
  static Uint8List denied() {
    final b = _buf(0.25);
    _bell(b, 0, 330, 0.12, 0.3, decay: 14);
    _bell(b, 0.1, 262, 0.15, 0.3, decay: 14);
    return wav(b);
  }

  /// Celebration arpeggio.
  static Uint8List complete() {
    final b = _buf(1.8);
    const notes = [72, 76, 79, 84, 88];
    for (var i = 0; i < notes.length; i++) {
      _bell(b, i * 0.11, _freq(notes[i]), 1.4, 0.22, decay: 3);
    }
    _bell(b, 0.6, _freq(84), 1.2, 0.18, decay: 2.5);
    _bell(b, 0.6, _freq(76), 1.2, 0.14, decay: 2.5);
    return wav(_normalise(b, 0.9));
  }

  static Uint8List star() {
    final b = _buf(0.5);
    _bell(b, 0, _freq(84), 0.5, 0.35, decay: 7);
    _bell(b, 0.05, _freq(91), 0.45, 0.2, decay: 8);
    return wav(b);
  }

  /// Calm looping background music: a pentatonic music-box melody over a
  /// soft pad, 4 bars of 4 chords (~19 s).
  static Uint8List music() {
    const bpm = 76.0;
    const beat = 60 / bpm;
    const bars = 6;
    final total = bars * 4 * beat;
    final b = _buf(total);
    // Chords (midi roots): C, Am, F, G, Em, F
    const chords = [
      [48, 55, 64],
      [45, 52, 60],
      [41, 48, 57],
      [43, 50, 59],
      [40, 47, 55],
      [41, 48, 57],
    ];
    // Pad
    for (var bar = 0; bar < bars; bar++) {
      final start = bar * 4 * beat;
      final len = 4 * beat;
      final s0 = (start * rate).round();
      final n = (len * rate).round();
      for (final m in chords[bar]) {
        final f = _freq(m);
        for (var i = 0; i < n && s0 + i < b.length; i++) {
          final t = i / rate;
          final env = math.min(1.0, t / 0.6) * math.min(1.0, (len - t) / 0.6);
          b[s0 + i] += (math.sin(2 * math.pi * f * t) + 0.2 * math.sin(2 * math.pi * f * 2 * t)) * env * 0.045;
        }
      }
    }
    // Melody (pentatonic C D E G A), deterministic pattern.
    const scale = [72, 74, 76, 79, 81, 84];
    const pattern = [
      [0, 2, 4, 2, 3, 2, 1, 2],
      [4, 3, 2, 0, 1, 2, 3, -1],
      [3, 4, 5, 4, 2, 3, 2, 0],
      [1, 2, 3, 1, 4, 3, 2, -1],
      [2, 1, 0, 1, 2, 4, 3, 2],
      [3, 2, 1, 0, 1, -1, 0, -1],
    ];
    for (var bar = 0; bar < bars; bar++) {
      for (var k = 0; k < 8; k++) {
        final idx = pattern[bar][k];
        if (idx < 0) continue;
        final start = (bar * 4 + k * 0.5) * beat;
        _bell(b, start, _freq(scale[idx]), 1.6, 0.11, decay: 2.8);
      }
    }
    // Fade loop seam slightly.
    return wav(_normalise(b, 0.7));
  }

  static Float64List _normalise(Float64List b, double peak) {
    var m = 0.0;
    for (final v in b) {
      m = math.max(m, v.abs());
    }
    if (m == 0) return b;
    final k = peak / m;
    for (var i = 0; i < b.length; i++) {
      b[i] *= k;
    }
    return b;
  }
}
