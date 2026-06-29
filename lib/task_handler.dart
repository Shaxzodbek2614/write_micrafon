// import 'package:flutter_foreground_task/flutter_foreground_task.dart';
// import 'recorder_service.dart';
//
// @pragma('vm:entry-point')
// void startCallback() {
//   FlutterForegroundTask.setTaskHandler(VoiceTaskHandler());
// }
//
// class VoiceTaskHandler extends TaskHandler {
//   @override
//   Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
//     print('🟢 Handler onStart — mikrofon shu yerda boshlanadi');
//     await RecorderService.startSegmentFromHandler();
//   }
//
//   @override
//   void onRepeatEvent(DateTime timestamp) {
//     // har 10 soniyada ishlaydi — monitoring uchun
//     print('💓 Handler tirik: ${DateTime.now().toString().substring(11, 19)}');
//   }
//
//   @override
//   Future<void> onDestroy(DateTime timestamp) async {
//     print('🔴 Handler destroy');
//     await RecorderService.stopFromHandler();
//   }
// }