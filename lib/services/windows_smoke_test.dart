import 'dart:io';

import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

import 'audio_preview.dart';
import 'ffmpeg_service.dart';
import 'media_tools.dart';
import 'waveform_service.dart';

Future<void> runWindowsSmokeTest({required bool verifyPreview}) async {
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
    await _verifyAudioPreview(clip);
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
    final originalFrame = await _frameChecksum(videoPath);
    final subtitleFrame = await _frameChecksum(subtitled.path);
    if (originalFrame == subtitleFrame) {
      throw StateError('The subtitle did not change the video frame.');
    }
    if (verifyPreview) await _verifyVideoPreview(subtitled);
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

Future<void> _verifyAudioPreview(File audio) async {
  final audioPlayer = AudioPlayer();
  try {
    final loadedDuration = await loadAudioPreview(audioPlayer, audio.path);
    if (loadedDuration == null ||
        loadedDuration < const Duration(milliseconds: 500)) {
      throw StateError('Windows audio preview did not report the audio duration.');
    }
    await audioPlayer.seek(const Duration(milliseconds: 250));
  } finally {
    await audioPlayer.dispose();
  }
}

Future<void> _verifyVideoPreview(File video) async {
  final videoPlayer = VideoPlayerController.file(video);
  try {
    await videoPlayer.initialize().timeout(const Duration(seconds: 15));
    if (videoPlayer.value.size.width != 320 ||
        videoPlayer.value.size.height != 240 ||
        videoPlayer.value.duration < const Duration(milliseconds: 900)) {
      throw StateError('Windows video preview reported unexpected media properties.');
    }
    await videoPlayer.seekTo(const Duration(milliseconds: 400));
  } finally {
    await videoPlayer.dispose();
  }
}

Future<String> _frameChecksum(String path) async {
  final frame = await MediaTools.ffmpeg([
    '-ss', '0.4', '-i', path, '-map', '0:v:0',
    '-frames:v', '1', '-f', 'framemd5', '-',
  ]);
  final lines = frame.stdout.toString().trim().split('\n');
  if (frame.exitCode != 0 || lines.last.startsWith('#')) {
    throw StateError('Could not decode a test video frame: ${frame.stderr}');
  }
  return lines.last.split(',').last.trim();
}
