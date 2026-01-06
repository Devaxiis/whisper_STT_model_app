import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../utils/constants.dart';

/// Audio yozish xizmati
class AudioRecordingService {
  final AudioRecorder _audioRecorder = AudioRecorder();

  /// Mikrofon ruxsati borligini tekshirish
  Future<bool> hasPermission() async {
    return await _audioRecorder.hasPermission();
  }

  /// Audio yozishni boshlash
  Future<String> startRecording() async {
    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    // MP3 format - kichikroq hajm, tezroq upload
    final path = '${directory.path}/audio_$timestamp.mp3';

    await _audioRecorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc, // MP3/AAC - siqilgan format
        bitRate: 64000, // Kamroq bitrate - kichikroq hajm
        sampleRate: AppConstants.audioSampleRate,
      ),
      path: path,
    );

    return path;
  }

  /// Audio yozishni to'xtatish
  Future<String?> stopRecording() async {
    return await _audioRecorder.stop();
  }

  /// Yozish jarayonida ekanligini tekshirish
  Future<bool> isRecording() async {
    return await _audioRecorder.isRecording();
  }

  /// Audio fayl hajmini tekshirish
  Future<int> getAudioFileSize(String path) async {
    final file = File(path);
    return await file.length();
  }

  /// Audio faylni o'chirish
  Future<void> deleteAudioFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      // Log error
      print('Audio faylni o\'chirishda xatolik: $e');
    }
  }

  /// Resurslarni tozalash
  void dispose() {
    _audioRecorder.dispose();
  }
}
