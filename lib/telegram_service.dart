import 'dart:io';
import 'package:dio/dio.dart';
import 'config.dart';

class TelegramService {
  static final Dio _dio = Dio();

  static Future<void> sendVoice(String filePath) async {
    try {
      final file = File(filePath);

      if (!await file.exists()) {
        print('❌ FAYL TOPILMADI: $filePath');
        return;
      }

      final fileSize = await file.length();
      print('✅ Fayl: $filePath ($fileSize bytes)');
      print('🔑 Token: ${Config.botToken}');
      print('💬 ChatId: ${Config.chatId}');

      final formData = FormData.fromMap({
        'chat_id': Config.chatId,
        'voice': await MultipartFile.fromFile(
          filePath,
          filename: 'voice_${DateTime.now().millisecondsSinceEpoch}.m4a',
        ),
        'caption': '🎙 ${DateTime.now().toString().substring(0, 16)}',
      });

      final response = await _dio.post(
        'https://api.telegram.org/bot${Config.botToken}/sendVoice',
        data: formData,
        options: Options(
          validateStatus: (status) => true, // xatolikda ham javobni ko'rish
        ),
      );

      // ✅ To'liq javobni ko'rish
      print('📨 Status: ${response.statusCode}');
      print('📨 Javob: ${response.data}');

      if (response.statusCode == 200) {
        await file.delete();
        print('✅ Yuborildi va fayl o\'chirildi');
      }

    } catch (e) {
      print('❌ XATOLIK: $e');
    }
  }
}