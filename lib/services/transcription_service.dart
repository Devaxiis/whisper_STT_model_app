import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

/// API response modeli
class TranscriptionResult {
  final bool success;
  final String? text;
  final String? errorMessage;
  final int? statusCode;

  const TranscriptionResult({
    required this.success,
    this.text,
    this.errorMessage,
    this.statusCode,
  });

  factory TranscriptionResult.success(String text) {
    return TranscriptionResult(success: true, text: text);
  }

  factory TranscriptionResult.error(String message, [int? statusCode]) {
    return TranscriptionResult(
      success: false,
      errorMessage: message,
      statusCode: statusCode,
    );
  }
}

/// Whisper API bilan ishlash xizmati
class TranscriptionService {
  // Lokal server uchun katta timeout (GPU bo'lmaganda sekin ishlaydi)
  static const Duration _localApiTimeout = Duration(minutes: 100);
  static const Duration _openAiApiTimeout = Duration(minutes: 60);

  /// Audio faylni textga o'girish
  ///
  /// [audioPath] - Audio fayl yo'li
  /// [language] - Til kodi (uz, ru, en)
  Future<TranscriptionResult> transcribeAudio(
    String audioPath, {
    required String language,
  }) async {
    try {
      final file = File(audioPath);

      // Fayl hajmini tekshirish
      final fileSize = await file.length();
      print('📁 Audio fayl hajmi: $fileSize bytes');

      if (fileSize == 0) {
        return TranscriptionResult.error('Audio fayl bo\'sh');
      }

      // API so'rovini tayyorlash
      // Lokal API uchun language query parametri (precise endpoint uchun majburiy)
      var endpoint = ApiConfig.transcriptionEndpoint;
      if (ApiConfig.useLocalApi) {
        endpoint = '$endpoint?language=$language';
      }

      final request = http.MultipartRequest('POST', Uri.parse(endpoint));

      // Headers - faqat OpenAI uchun Authorization kerak
      if (ApiConfig.requiresAuth) {
        request.headers['Authorization'] = 'Bearer ${ApiConfig.openAiApiKey}';
        request.fields['model'] = 'whisper-1';
      }

      // Audio faylni qo'shish
      print('📤 API ga yuborilmoqda: $endpoint');
      print('📤 File path: ${file.path}');
      print(
        '⏳ Kutish vaqti: ${ApiConfig.useLocalApi ? "10 daqiqa" : "60 soniya"}',
      );

      // Fayl kengaytmasini aniqlash
      final extension = file.path.split('.').last;
      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path,
          filename: 'audio.$extension',
        ),
      );

      // Timeout bilan so'rov yuborish
      final timeout = ApiConfig.useLocalApi
          ? _localApiTimeout
          : _openAiApiTimeout;

      final response = await request.send().timeout(
        timeout,
        onTimeout: () {
          throw TimeoutException(
            'Server javob bermadi (${timeout.inSeconds} soniya kutildi). '
            'GPU bo\'lmaganda Whisper sekin ishlaydi, yana urinib ko\'ring.',
          );
        },
      );

      final responseBody = await response.stream.bytesToString();

      print('📥 Response Status: ${response.statusCode}');
      print('📄 Response Body: $responseBody');

      // Javobni qayta ishlash
      if (response.statusCode == 200) {
        return _handleSuccessResponse(responseBody);
      } else {
        return _handleErrorResponse(response.statusCode, responseBody);
      }
    } on TimeoutException catch (e) {
      print('⏱️ Timeout: $e');
      return TranscriptionResult.error(
        '⏱️ Server javob bermadi\n\n'
        'GPU bo\'lmasa Whisper sekin ishlaydi.\n'
        'Iltimos:\n'
        '• Qisqaroq audio yuboring\n'
        '• Yoki server loglarini tekshiring\n'
        '• Yoki GPU qo\'shing 😊',
      );
    } on SocketException catch (e) {
      print('🔌 Network error: $e');
      return TranscriptionResult.error(
        '🔌 Serverga ulanib bo\'lmadi\n\n'
        'Tekshiring:\n'
        '• Server ishga tushganmi?\n'
        '• IP manzil to\'g\'ri: ${ApiConfig.localBaseUrl}\n'
        '• Bir xil Wi-Fi da bo\'lishingiz kerak',
      );
    } catch (e) {
      print('❌ Exception: $e');
      return TranscriptionResult.error('Xatolik yuz berdi: $e');
    }
  }

  /// Muvaffaqiyatli javobni qayta ishlash
  TranscriptionResult _handleSuccessResponse(String responseBody) {
    try {
      final jsonResponse = json.decode(responseBody);

      // Lokal API response formati: {success: true, text: "...", language: "uz"}
      // OpenAI API response formati: {text: "..."}

      String? text;
      if (ApiConfig.useLocalApi) {
        // Lokal API
        final success = jsonResponse['success'] as bool?;
        if (success != true) {
          return TranscriptionResult.error('Server xatolik qaytardi');
        }
        text = jsonResponse['text'] as String?;
      } else {
        // OpenAI API
        text = jsonResponse['text'] as String?;
      }

      if (text != null && text.isNotEmpty) {
        return TranscriptionResult.success(text);
      } else {
        return TranscriptionResult.error('Matn topilmadi yoki bo\'sh');
      }
    } catch (e) {
      return TranscriptionResult.error('Javobni o\'qishda xatolik: $e');
    }
  }

  /// Xatolik javobini qayta ishlash
  TranscriptionResult _handleErrorResponse(
    int statusCode,
    String responseBody,
  ) {
    String errorMessage = 'API Xatolik ($statusCode)';

    // JSON xatolikni parse qilish
    try {
      final errorJson = json.decode(responseBody);
      if (errorJson['error'] != null) {
        final error = errorJson['error'];
        if (error['message'] != null) {
          errorMessage += '\n\nXato: ${error['message']}';
        }
        if (error['type'] != null) {
          errorMessage += '\nTuri: ${error['type']}';
        }
      }
    } catch (e) {
      errorMessage += '\n\n$responseBody';
    }

    // Xatolik turiga qarab yo'riqnoma
    errorMessage += '\n\n${_getErrorGuidance(statusCode)}';

    return TranscriptionResult.error(errorMessage, statusCode);
  }

  /// Xatolik turiga qarab yo'riqnoma
  String _getErrorGuidance(int statusCode) {
    // Lokal API uchun boshqacha xabarlar
    if (ApiConfig.useLocalApi) {
      switch (statusCode) {
        case 400:
          return '⚠️ Noto\'g\'ri so\'rov.\n'
              'Audio fayl formati noto\'g\'ri bo\'lishi mumkin.';
        case 404:
          return '❌ API topilmadi.\n\n'
              '🔧 Tekshiring:\n'
              '1. Lokal Whisper server ishga tushganmi?\n'
              '2. URL to\'g\'ri: ${ApiConfig.localBaseUrl}\n'
              '3. Port to\'g\'ri: ${ApiConfig.localBaseUrl}';
        case 500:
        case 502:
        case 503:
          return '🌐 Server xatosi.\n'
              'Lokal Whisper server to\'g\'ri ishlamayapti.';
        default:
          if (statusCode == 0 || statusCode < 0) {
            return '🔌 Server bilan bog\'lanib bo\'lmadi.\n\n'
                '🔧 Tekshiring:\n'
                '1. Whisper server ishga tushganmi: ${ApiConfig.localBaseUrl}/health\n'
                '2. Android emulator: localHost ni "10.0.2.2" ga o\'zgartiring\n'
                '3. Real qurilma: kompyuter IP manzilini ishlating (masalan: 192.168.1.100)';
          }
          return 'Server bilan bog\'lanishda muammo.';
      }
    }

    // OpenAI API uchun eski xabarlar
    switch (statusCode) {
      case 401:
        return '❌ API kalit noto\'g\'ri yoki yaroqsiz.\n\n'
            '🔑 Tekshiring:\n'
            '1. API kalit to\'g\'ri nusxa olinganmi\n'
            '2. OpenAI hisobingiz faolmi\n'
            '3. API kalit o\'chirilmaganmi';
      case 429:
        return '⚠️ Juda ko\'p so\'rov yoki kredit yetarli emas.\n\n'
            '💳 Tekshiring:\n'
            '1. OpenAI billing sahifasiga kiring\n'
            '2. Kredit kartangiz qo\'shilganmi\n'
            '3. Hisobingizda pul bormi';
      case 500:
      case 502:
      case 503:
        return '🌐 OpenAI server xatosi.\n'
            'Bir oz kutib qaytadan urinib ko\'ring.';
      default:
        return 'Internet ulanishingizni tekshiring.';
    }
  }
}
