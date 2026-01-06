/// API konfiguratsiyasi va konstantalar
class ApiConfig {
  // Lokal Whisper API - OpenAI API kaliti kerak emas!
  static const bool useLocalApi = true;

  // Lokal API URL
  // Android emulator uchun: 10.0.2.2
  // iOS simulator uchun: localhost
  // Real qurilma uchun: kompyuter IP manzili
  static const String localHost = '192.168.1.101'; // Kompyuter IP manzili
  static const String localPort = '8000';

  static String get localBaseUrl => 'http://$localHost:$localPort';
  // Mobil ilovalar uchun - til majburiy, eng aniq natija
  static String get localTranscriptionEndpoint =>
      '$localBaseUrl/transcribe/precise';

  // OpenAI API (agar kerak bo'lsa)
  static const String openAiApiKey = '';
  static const String openAiBaseUrl = 'https://api.openai.com/v1';
  static const String openAiTranscriptionEndpoint =
      '$openAiBaseUrl/audio/transcriptions';

  // Qaysi API ishlatilishi
  static String get transcriptionEndpoint =>
      useLocalApi ? localTranscriptionEndpoint : openAiTranscriptionEndpoint;

  static bool get requiresAuth => !useLocalApi;

  // Private constructor - singleton pattern
  ApiConfig._();
}
