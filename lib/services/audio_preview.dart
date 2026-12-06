import 'dart:async';

import 'package:just_audio/just_audio.dart';

/// Windows reports the duration on the playback event stream after loading.
Future<Duration?> loadAudioPreview(AudioPlayer player, String path) async {
  final loadedDuration = await player.setFilePath(path).timeout(
    const Duration(seconds: 15),
    onTimeout: () => throw TimeoutException('تعذّر تحميل معاينة الصوت في Windows.'),
  );
  final duration = loadedDuration ?? player.duration;
  if (duration != null && duration > Duration.zero) return duration;
  try {
    return await player.durationStream
        .timeout(const Duration(seconds: 5))
        .firstWhere((value) => value != null && value > Duration.zero);
  } on TimeoutException {
    return null;
  }
}
