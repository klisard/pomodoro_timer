import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import '../constants.dart';

class AudioService {
  AudioService._();
  static final instance = AudioService._();

  final AudioPlayer _player = AudioPlayer();

  Future<void> play(SoundType type, double volume) async {
    if (type == SoundType.silent) return;
    await _player.setVolume(volume);
    final bytes = _generate(type);
    await _player.play(BytesSource(bytes));
  }

  void dispose() => _player.dispose();

  // ── WAV generation ────────────────────────────────────────────────────────

  static Uint8List _generate(SoundType type) {
    switch (type) {
      case SoundType.bell:
        return _bell();
      case SoundType.chime:
        return _chime();
      case SoundType.digital:
        return _digital();
      case SoundType.soft:
        return _soft();
      case SoundType.alert:
        return _alert();
      case SoundType.silent:
        return _silence();
    }
  }

  // Single 880 Hz sine, 700 ms, smooth fade-out
  static Uint8List _bell() => _sineWave(880, 700, 0.6);

  // Ascending C5→E5→G5, 220 ms each
  static Uint8List _chime() {
    const sr = 44100;
    const noteMs = 220;
    const freqs = [523.25, 659.25, 783.99];
    final noteSamples = sr * noteMs ~/ 1000;
    final total = noteSamples * freqs.length;
    final pcm = Int16List(total);

    for (int n = 0; n < freqs.length; n++) {
      final offset = n * noteSamples;
      for (int i = 0; i < noteSamples; i++) {
        final env = i < 100
            ? i / 100.0
            : i > noteSamples - 400
                ? (noteSamples - i) / 400.0
                : 1.0;
        pcm[offset + i] =
            (sin(2 * pi * freqs[n] * i / sr) * 32767 * 0.55 * env)
                .round()
                .clamp(-32768, 32767);
      }
    }
    return _wrapWav(pcm, sr);
  }

  // Two short 440 Hz square-ish bursts
  static Uint8List _digital() {
    const sr = 44100;
    const burstMs = 120;
    const gapMs = 80;
    final burstSamples = sr * burstMs ~/ 1000;
    final gapSamples = sr * gapMs ~/ 1000;
    final total = (burstSamples + gapSamples) * 2 - gapSamples;
    final pcm = Int16List(total);

    void writeBurst(int offset) {
      for (int i = 0; i < burstSamples; i++) {
        final s = sin(2 * pi * 880 * i / sr);
        // add 3rd harmonic for digital feel
        final s3 = sin(2 * pi * 880 * 3 * i / sr) * 0.3;
        final env = i < 50 ? i / 50.0 : i > burstSamples - 100 ? (burstSamples - i) / 100.0 : 1.0;
        pcm[offset + i] =
            ((s + s3) * 32767 * 0.45 * env).round().clamp(-32768, 32767);
      }
    }

    writeBurst(0);
    writeBurst(burstSamples + gapSamples);
    return _wrapWav(pcm, sr);
  }

  // Gentle 440 Hz sine, 1.5 s, slow fade in + out
  static Uint8List _soft() => _sineWave(440, 1500, 0.4, fadeInMs: 300, fadeOutMs: 600);

  // Three sharp 1 kHz pips
  static Uint8List _alert() {
    const sr = 44100;
    const pipMs = 100;
    const gapMs = 60;
    final pipSamples = sr * pipMs ~/ 1000;
    final gapSamples = sr * gapMs ~/ 1000;
    final total = (pipSamples + gapSamples) * 3 - gapSamples;
    final pcm = Int16List(total);

    for (int b = 0; b < 3; b++) {
      final offset = b * (pipSamples + gapSamples);
      for (int i = 0; i < pipSamples; i++) {
        final env = i < 30 ? i / 30.0 : i > pipSamples - 50 ? (pipSamples - i) / 50.0 : 1.0;
        pcm[offset + i] =
            (sin(2 * pi * 1000 * i / sr) * 32767 * 0.55 * env)
                .round()
                .clamp(-32768, 32767);
      }
    }
    return _wrapWav(pcm, sr);
  }

  static Uint8List _silence() => _wrapWav(Int16List(1), 44100);

  // ── Helpers ───────────────────────────────────────────────────────────────

  static Uint8List _sineWave(
    double freq,
    int durationMs,
    double amplitude, {
    int fadeInMs = 0,
    int fadeOutMs = 80,
  }) {
    const sr = 44100;
    final total = sr * durationMs ~/ 1000;
    final fadeIn = sr * fadeInMs ~/ 1000;
    final fadeOut = sr * fadeOutMs ~/ 1000;
    final pcm = Int16List(total);

    for (int i = 0; i < total; i++) {
      double env = 1.0;
      if (fadeIn > 0 && i < fadeIn) env = i / fadeIn;
      if (i > total - fadeOut) env *= (total - i) / fadeOut;
      pcm[i] = (sin(2 * pi * freq * i / sr) * 32767 * amplitude * env)
          .round()
          .clamp(-32768, 32767);
    }
    return _wrapWav(pcm, sr);
  }

  static Uint8List _wrapWav(Int16List pcm, int sr) {
    final dataSize = pcm.length * 2;
    final buf = ByteData(44 + dataSize);
    // RIFF
    buf.setUint8(0, 0x52); buf.setUint8(1, 0x49);
    buf.setUint8(2, 0x46); buf.setUint8(3, 0x46);
    buf.setUint32(4, 36 + dataSize, Endian.little);
    buf.setUint8(8, 0x57); buf.setUint8(9, 0x41);
    buf.setUint8(10, 0x56); buf.setUint8(11, 0x45);
    // fmt
    buf.setUint8(12, 0x66); buf.setUint8(13, 0x6D);
    buf.setUint8(14, 0x74); buf.setUint8(15, 0x20);
    buf.setUint32(16, 16, Endian.little);
    buf.setUint16(20, 1, Endian.little); // PCM
    buf.setUint16(22, 1, Endian.little); // mono
    buf.setUint32(24, sr, Endian.little);
    buf.setUint32(28, sr * 2, Endian.little);
    buf.setUint16(32, 2, Endian.little);
    buf.setUint16(34, 16, Endian.little);
    // data
    buf.setUint8(36, 0x64); buf.setUint8(37, 0x61);
    buf.setUint8(38, 0x74); buf.setUint8(39, 0x61);
    buf.setUint32(40, dataSize, Endian.little);
    for (int i = 0; i < pcm.length; i++) {
      buf.setInt16(44 + i * 2, pcm[i], Endian.little);
    }
    return buf.buffer.asUint8List();
  }
}
