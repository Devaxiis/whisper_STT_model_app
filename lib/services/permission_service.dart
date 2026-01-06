import 'package:permission_handler/permission_handler.dart';

/// Ruxsatlarni boshqarish xizmati
class PermissionService {
  /// Mikrofon ruxsatini tekshirish
  Future<bool> hasMicrophonePermission() async {
    final status = await Permission.microphone.status;
    return status.isGranted;
  }

  /// Mikrofon ruxsatini so'rash
  Future<bool> requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  /// Ruxsat holatini olish
  Future<PermissionStatus> getMicrophonePermissionStatus() async {
    return await Permission.microphone.status;
  }

  /// Sozlamalarga o'tish (agar ruxsat rad etilgan bo'lsa)
  Future<bool> openAppSettings() async {
    return await openAppSettings();
  }
}
