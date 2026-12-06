import 'dart:io';

import 'package:path/path.dart' as p;

class MediaTools {
  static Future<ProcessResult> ffmpeg(
    List<String> arguments, {
    String? workingDirectory,
  }) => _run(
    'ffmpeg',
    ['-nostdin', '-hide_banner', '-loglevel', 'error', ...arguments],
    workingDirectory: workingDirectory,
  );

  static Future<ProcessResult> ffprobe(List<String> arguments) =>
      _run('ffprobe', ['-v', 'error', ...arguments]);

  static Future<ProcessResult> _run(
    String tool,
    List<String> arguments, {
    String? workingDirectory,
  }) async {
    final executable = '$tool.exe';
    final appDirectory = p.dirname(Platform.resolvedExecutable);
    final bundled = p.join(
      appDirectory, 'ffmpeg', 'ffmpeg-n8.1.4-3-gdda796fddf-win64-gpl-8.1',
      'bin', executable,
    );
    final developmentDirectory = Platform.environment['WE_CUT_FFMPEG_DIR'];
    final path = await File(bundled).exists()
        ? bundled
        : developmentDirectory == null
        ? executable
        : p.absolute(developmentDirectory, executable);
    try {
      return await Process.run(
        path,
        arguments,
        workingDirectory: workingDirectory,
        stderrEncoding: const SystemEncoding(),
      );
    } on ProcessException catch (error) {
      throw StateError('تعذر تشغيل $tool. أعد تثبيت WE CUT Desktop أو تحقق من إعداد FFmpeg. ${error.message}');
    }
  }
}
