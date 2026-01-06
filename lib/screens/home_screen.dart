import 'dart:io';
import 'package:flutter/material.dart';
import '../models/recording_state.dart';
import '../services/audio_service.dart';
import '../services/permission_service.dart';
import '../services/transcription_service.dart';
import '../widgets/microphone_button.dart';
import '../widgets/transcription_display.dart';
import '../widgets/audio_preview_sheet.dart';
import '../utils/constants.dart';

/// Asosiy ekran - Whisper STT
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Services
  final AudioRecordingService _audioService = AudioRecordingService();
  final PermissionService _permissionService = PermissionService();
  final TranscriptionService _transcriptionService = TranscriptionService();

  // State
  RecordingState _state = RecordingState.initial();
  String _selectedLanguage = 'uz'; // Default: O'zbek tili

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }

  /// Recording holatini yangilash
  void _updateState(RecordingState newState) {
    if (mounted) {
      setState(() {
        _state = newState;
      });
    }
  }

  /// Xatolikni ko'rsatish
  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    }
  }

  /// Ruxsat so'rash
  Future<void> _requestPermission() async {
    final granted = await _permissionService.requestMicrophonePermission();
    if (!granted && mounted) {
      _showError(AppConstants.permissionDeniedText);
    }
  }

  /// Recording boshlash
  Future<void> _startRecording() async {
    try {
      // Ruxsatni tekshirish
      if (!await _audioService.hasPermission()) {
        await _requestPermission();
        return;
      }

      // Recording boshlash
      final audioPath = await _audioService.startRecording();
      _updateState(_state.copyWithRecording(audioPath));
    } catch (e) {
      _showError('Xatolik: $e');
    }
  }

  /// Recording to'xtatish va preview ko'rsatish
  Future<void> _stopRecording() async {
    try {
      // Recording to'xtatish
      final path = await _audioService.stopRecording();

      if (path == null) {
        _showError('Audio fayl saqlanmadi');
        _updateState(_state.copyWithIdle());
        return;
      }

      // Fayl hajmini tekshirish
      final fileSize = await _audioService.getAudioFileSize(path);
      if (fileSize == 0) {
        _showError(AppConstants.emptyAudioError);
        _updateState(_state.copyWithIdle());
        return;
      }

      // Idle holatiga qaytish (preview ko'rsatish uchun)
      _updateState(_state.copyWithIdle());

      // Audio preview bottom sheet ko'rsatish
      if (!mounted) return;
      await _showAudioPreview(path);
    } catch (e) {
      _updateState(_state.copyWithError('Xatolik: $e'));
    }
  }

  /// Audio preview bottom sheet ko'rsatish
  Future<void> _showAudioPreview(String audioPath) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
      builder: (context) => AudioPreviewSheet(
        audioPath: audioPath,
        onSend: () {
          Navigator.pop(context);
          _sendAudioForTranscription(audioPath);
        },
        onDelete: () {
          Navigator.pop(context);
          _deleteAudio(audioPath);
        },
      ),
    );
  }

  /// Audioni transkriptsiya qilish uchun yuborish
  Future<void> _sendAudioForTranscription(String path) async {
    try {
      // Processing holatiga o'tish
      _updateState(_state.copyWithProcessing());

      // Transkriptsiya qilish (tanlangan til bilan)
      final result = await _transcriptionService.transcribeAudio(
        path,
        language: _selectedLanguage,
      );

      // Natijani ko'rsatish
      if (result.success && result.text != null) {
        _updateState(_state.copyWithCompleted(result.text!));
      } else {
        _updateState(
          _state.copyWithError(result.errorMessage ?? 'Noma\'lum xatolik'),
        );
      }
    } catch (e) {
      _updateState(_state.copyWithError('Xatolik: $e'));
    }
  }

  /// Audioni o'chirish va qayta yozishga tayyor bo'lish
  Future<void> _deleteAudio(String path) async {
    try {
      // Faylni o'chirish
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
      // Idle holatiga qaytish
      _updateState(RecordingState.initial());
    } catch (e) {
      _showError('Faylni o\'chirishda xatolik: $e');
    }
  }

  /// Tugma bosilganda
  Future<void> _handleButtonPressed() async {
    if (_state.isRecording) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appTitle),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Til tanlash
              if (!_state.isRecording && !_state.isProcessing)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedLanguage,
                    decoration: InputDecoration(
                      labelText: 'Til / Язык / Language',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      prefixIcon: const Icon(Icons.language),
                    ),
                    items: AppConstants.supportedLanguages.entries.map((entry) {
                      return DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedLanguage = value;
                        });
                      }
                    },
                  ),
                ),
              // Mikrofon tugmasi
              MicrophoneButton(
                isRecording: _state.isRecording,
                isProcessing: _state.isProcessing,
                onPressed: _handleButtonPressed,
              ),
              const SizedBox(height: 40),
              // Natijani ko'rsatish
              TranscriptionDisplay(
                text: _state.transcribedText,
                isProcessing: _state.isProcessing,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
