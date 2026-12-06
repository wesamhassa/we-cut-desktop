import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:path/path.dart' as p;

import 'screens/home_screen.dart';
import 'services/windows_smoke_test.dart';

void main(List<String> args) {
  WidgetsFlutterBinding.ensureInitialized();
  final bundledLibmpv = p.join(
    p.dirname(Platform.resolvedExecutable), 'mpv', 'libmpv-2.dll',
  );
  JustAudioMediaKit.ensureInitialized(
    linux: false,
    libmpv: Platform.environment['WE_CUT_LIBMPV'] ?? bundledLibmpv,
  );
  JustAudioMediaKit.title = 'WE CUT Desktop';
  if (args.length == 1 &&
      (args.single == '--smoke-test' || args.single == '--smoke-test-preview')) {
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      _failSmokeTest(details.exception, details.stack);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      _failSmokeTest(error, stack);
    };
    final verifyPreview = args.single == '--smoke-test-preview';
    runApp(WeCutApp(onFirstFrame: () => _completeSmokeTest(verifyPreview)));
    return;
  }
  runApp(const WeCutApp());
}

void _completeSmokeTest(bool verifyPreview) async {
  try {
    await runWindowsSmokeTest(verifyPreview: verifyPreview)
        .timeout(const Duration(seconds: 90));
  } catch (error, stack) {
    _failSmokeTest(error, stack);
  }
  exit(0);
}

Never _failSmokeTest(Object error, StackTrace? stack) {
  final failure = '$error\n${stack ?? ''}';
  final log = Platform.environment['WE_CUT_SMOKE_LOG'];
  if (log != null) {
    File(log).writeAsStringSync(failure, flush: true);
  } else {
    stderr.writeln(failure);
  }
  exit(1);
}

class WeCutApp extends StatelessWidget {
  const WeCutApp({super.key, this.onFirstFrame});

  final VoidCallback? onFirstFrame;

  @override
  Widget build(BuildContext context) {
    final ready = onFirstFrame;
    if (ready != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => ready());
    }
    const primarySeedColor = Color(0xFF4A91C2);

    return MaterialApp(
      title: 'WE CUT Desktop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Cairo',
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primarySeedColor,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F9FC),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Color(0xFF4A91C2),
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
        ),
        dividerColor: const Color(0xFFDCE8F0),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFFBFDFF),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD5E5EF)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD5E5EF)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF4A91C2), width: 1.5),
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: const Color(0xFFFFFFFF),
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFDCE8F0)),
          ),
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const HomeScreen(),
    );
  }
}
