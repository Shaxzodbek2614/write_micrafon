import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:permission_handler/permission_handler.dart';
import 'recorder_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Bu shart!
  FlutterForegroundTask.initCommunicationPort();

  RecorderService.initForegroundTask();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ovozli jurnal',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: WithForegroundTask(child: const HomePage()),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isRecording = false;

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      await RecorderService.stopRecording();
      setState(() => _isRecording = false);
    } else {
      // Ruxsat so'rash
      final micStatus = await Permission.microphone.request();
      final notifStatus = await Permission.notification.request();

      if (!micStatus.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mikrofon ruxsati kerak!')),
        );
        return;
      }

      await RecorderService.startRecording();
      setState(() => _isRecording = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _isRecording ? Icons.graphic_eq : Icons.mic_none,
                size: 80,
                color: _isRecording ? Colors.red : Colors.white54,
              ),
              const SizedBox(height: 24),
              Text(
                _isRecording ? 'Yozilmoqda...' : 'Boshlash uchun bosing',
                style: TextStyle(
                  color: _isRecording ? Colors.red : Colors.white54,
                  fontSize: 18,
                ),
              ),
              if (_isRecording) ...[
                const SizedBox(height: 8),
                const Text(
                  'Har 30 daqiqada Telegram ga yuboriladi',
                  style: TextStyle(color: Colors.white38, fontSize: 13),
                ),
              ],
              const SizedBox(height: 48),
              GestureDetector(
                onTap: _toggleRecording,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isRecording ? Colors.red : Colors.white12,
                    border: Border.all(
                      color: _isRecording ? Colors.red : Colors.white38,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    _isRecording ? Icons.stop : Icons.mic,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}