import 'dart:async';
import 'dart:io';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'telegram_service.dart';
import 'config.dart';

class RecorderService {
  static AudioRecorder? _recorder;
  static Timer? _timer;
  static String? _currentFilePath;
  static bool _isRecording = false;

  static bool get isRecording => _isRecording;

  static void initForegroundTask() {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'voice_recorder',
        channelName: 'Ovozli yozuv',
        channelDescription: 'Fon rejimida audio yozilmoqda',
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: true,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(10000),
        autoRunOnBoot: false,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  static Future<void> startRecording() async {
    if (_isRecording) return;

    print('🚀 startRecording boshlandi');

    // 1. Avval foreground serviceni yoqamiz
    await FlutterForegroundTask.startService(
      serviceId: 1001,
      notificationTitle: '🎙 Yozilmoqda',
      notificationText: 'Har ${Config.intervalMinutes} daqiqada yuboriladi',
      // callback YO'Q — shu yerning o'zida boshlaymiz
    );

    print('✅ Foreground service ishga tushdi');

    // 2. Recorder yaratamiz
    _recorder = AudioRecorder();

    // 3. Ruxsatni tekshiramiz
    final hasPermission = await _recorder!.hasPermission();
    print('🎤 Mikrofon ruxsati: $hasPermission');

    if (!hasPermission) {
      print('❌ Mikrofon ruxsati berilmagan!');
      await FlutterForegroundTask.stopService();
      return;
    }

    _isRecording = true;

    // 4. Yozuvni boshlaymiz
    await _startNewSegment();

    // 5. Timer
    _timer = Timer.periodic(
      Duration(minutes: Config.intervalMinutes),
          (_) async {
        print('⏱ Timer — rotate boshlandi');
        await _rotateSegment();
      },
    );

    print('✅ Hamma narsa ishga tushdi');
  }

  static Future<void> stopRecording() async {
    print('🛑 stopRecording');
    _timer?.cancel();
    _timer = null;
    _isRecording = false;

    try {
      final path = await _recorder?.stop();
      if (path != null) {
        final file = File(path);
        if (await file.exists() && await file.length() > 1000) {
          await TelegramService.sendVoice(path);
        }
      }
    } catch (e) {
      print('❌ stop xatolik: $e');
    }

    _recorder?.dispose();
    _recorder = null;
    await FlutterForegroundTask.stopService();
  }

  static Future<void> _startNewSegment() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      _currentFilePath = '${dir.path}/voice_$timestamp.m4a';

      await _recorder!.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          sampleRate: 16000,
          bitRate: 32000,
          numChannels: 1,
        ),
        path: _currentFilePath!,
      );

      print('🎙 Segment boshlandi: $_currentFilePath');

      // Tekshirish
      await Future.delayed(const Duration(seconds: 2));
      final isRec = await _recorder?.isRecording() ?? false;
      print('🔴 Yozilayaptimi: $isRec');
    } catch (e) {
      print('❌ _startNewSegment xatolik: $e');
    }
  }

  static Future<void> _rotateSegment() async {
    final oldPath = _currentFilePath;

    try {
      final stoppedPath = await _recorder?.stop();
      await _startNewSegment();

      final pathToSend = stoppedPath ?? oldPath;
      if (pathToSend != null) {
        final file = File(pathToSend);
        if (await file.exists()) {
          final size = await file.length();
          print('📤 Yuborish: $pathToSend ($size bytes)');
          if (size > 1000) {
            await TelegramService.sendVoice(pathToSend);
          } else {
            print('⚠️ Fayl kichik: $size bytes');
          }
        }
      }
    } catch (e) {
      print('❌ _rotateSegment xatolik: $e');
    }

    await FlutterForegroundTask.updateService(
      notificationTitle: '🎙 Yozilmoqda',
      notificationText: 'Oxirgi: ${DateTime.now().toString().substring(11, 16)}',
    );
  }
}