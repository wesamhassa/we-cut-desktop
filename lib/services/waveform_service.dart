import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'media_tools.dart';
import 'waveform_peaks.dart';

class WaveformService {
  static Future<List<double>> extract(String input, Duration duration) async {
    if (duration <= Duration.zero || duration > const Duration(hours: 24)) {
      throw const FormatException('Unsupported duration');
    }
    final source = File(input);
    if (!await source.exists()) {
      throw const FormatException('Invalid audio path');
    }
    final root = await getTemporaryDirectory();
    final dir = await root.createTemp('wecut_wave_');
    try {
      final out = File(p.join(dir.path, 'audio.pcm'));
      final seconds = duration.inMilliseconds / 1000;
      final conversion = await MediaTools.ffmpeg([
        '-y', '-i', input, '-t', '$seconds', '-map', '0:a:0',
        '-vn', '-ac', '1', '-ar', '1000', '-f', 's16le', out.path,
      ]);
      if (conversion.exitCode != 0 || !await out.exists()) {
        throw const FormatException('Waveform extraction failed');
      }
      final length = await out.length();
      if (length > 173000000 || length < 2 || length.isOdd) throw const FormatException('Invalid PCM size');
      final bins = length ~/ 2 < 120 ? length ~/ 2 : 120;
      final result = <double>[];
      final reader = await out.open();
      try {
        final samples = length ~/ 2;
        for (var i = 0; i < bins; i++) {
          final start = i * samples ~/ bins;
          final end = (i + 1) * samples ~/ bins;
          await reader.setPosition(start * 2);
          var remaining = (end - start) * 2;
          var peak = 0.0;
          while (remaining > 0) {
            final bytes = await reader.read(remaining > 65536 ? 65536 : remaining);
            if (bytes.isEmpty) throw const FormatException('Truncated PCM');
            final p = WaveformPeaks.fromPcm(bytes, bins: 1).single;
            if (p > peak) peak = p;
            remaining -= bytes.length;
          }
          result.add(peak);
        }
      } finally { await reader.close(); }
      return result;
    } finally { await dir.delete(recursive: true); }
  }
}
