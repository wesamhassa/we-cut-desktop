import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import 'ffmpeg_service.dart';
import 'media_tools.dart';
import 'waveform_service.dart';

Future<void> runWindowsSmokeTest() async {
  await SharedPreferences.getInstance();
  final fixtures = await Directory.systemTemp.createTemp('wecut smoke ');
  final outputs = <File>[];
  try {
    final input = p.join(fixtures.path, 'صوت الاختبار.wav');
    final audio = await MediaTools.ffmpeg([
      '-y', '-f', 'lavfi', '-i', 'sine=frequency=440:duration=1', input,
    ]);
    if (audio.exitCode != 0) throw StateError(audio.stderr.toString());

    const duration = Duration(milliseconds: 600);
    final clip = await FFmpegService.trimAudio(
      input: input,
      start: Duration.zero,
      end: duration,
    );
    outputs.add(clip);
    final peaks = await WaveformService.extract(clip.path, duration);
    if (peaks.isEmpty || !peaks.any((peak) => peak > 0)) {
      throw StateError('The waveform does not contain the test tone.');
    }

    final videoPath = p.join(fixtures.path, 'لقطة اختبار.mp4');
    final video = await MediaTools.ffmpeg([
      '-y', '-f', 'lavfi', '-i', 'color=size=320x240:duration=1',
      '-c:v', 'libx264', videoPath,
    ]);
    if (video.exitCode != 0) throw StateError(video.stderr.toString());
    final captions = await File(p.join(fixtures.path, 'ترجمة.srt'))
        .writeAsString('1\n00:00:00,000 --> 00:00:00,900\nاختبار WE CUT\n');
    final subtitled = await FFmpegService.burnSubtitles(
      input: videoPath,
      subtitlePath: captions.path,
      fontSize: 24,
      font: 'Noto Naskh Arabic',
      color: 'white',
      alignment: 2,
    );
    outputs.add(subtitled);
    final merged = await FFmpegService.mergeVideos(
      inputs: [videoPath, subtitled.path],
    );
    outputs.add(merged);
    outputs.add(await FFmpegService.extractAudio(videoPath: merged.path));
  } finally {
    for (final file in outputs) {
      await file.delete();
    }
    await fixtures.delete(recursive: true);
  }
}
