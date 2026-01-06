import 'package:flutter/material.dart';

/// Ilova bo'ylab ishlatiladigan konstantalar
class AppConstants {
  // Audio sozlamalari
  static const int audioBitRate = 128000;
  static const int audioSampleRate = 16000;

  // UI matnlar
  static const String appTitle = 'Whisper STT';
  static const String startRecordingText = 'Yozib olishni boshlash';
  static const String stopRecordingText = 'To\'xtatish';
  static const String processingText = 'Matn tayyorlanmoqda...';
  static const String transcriptionLabel = 'Transkriptsiya:';
  static const String permissionDeniedText = 'Mikrofon ruxsati kerak!';
  static const String emptyAudioError = 'Xatolik: Audio fayl bo\'sh';

  // UI o'lchamlari
  static const double microphoneIconSize = 150.0;
  static const double microphoneInnerIconSize = 80.0;
  static const double defaultPadding = 20.0;
  static const double buttonPaddingHorizontal = 30.0;
  static const double buttonPaddingVertical = 15.0;
  static const double buttonFontSize = 18.0;
  static const double titleFontSize = 18.0;
  static const double contentFontSize = 16.0;
  static const double borderRadius = 10.0;
  static const double shadowBlurRadius = 20.0;
  static const double shadowSpreadRadius = 5.0;

  // Ranglar
  static const Color recordingColor = Colors.red;
  static const Color idleColor = Colors.blue;
  static final Color errorColor = Colors.red;
  static final Color? containerBackgroundColor = Colors.grey[100];
  static final Color? containerBorderColor = Colors.grey[300];

  // Qo'llab-quvvatlanadigan tillar
  static const Map<String, String> supportedLanguages = {
    'uz': '🇺🇿 O\'zbek',
    'ru': '🇷🇺 Русский',
    'en': '🇬🇧 English',
  };

  // Private constructor
  AppConstants._();
}
