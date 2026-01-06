/// Recording holati uchun enum
enum RecordingStatus { idle, recording, processing, completed, error }

/// Audio yozish holati modeli
class RecordingState {
  final RecordingStatus status;
  final String transcribedText;
  final String? audioPath;
  final String? errorMessage;

  const RecordingState({
    required this.status,
    this.transcribedText = '',
    this.audioPath,
    this.errorMessage,
  });

  /// Boshlang'ich holat
  factory RecordingState.initial() {
    return const RecordingState(status: RecordingStatus.idle);
  }

  /// Recording boshlangan holat
  RecordingState copyWithRecording(String audioPath) {
    return RecordingState(
      status: RecordingStatus.recording,
      audioPath: audioPath,
      transcribedText: '',
    );
  }

  /// Processing holati
  RecordingState copyWithProcessing() {
    return RecordingState(
      status: RecordingStatus.processing,
      audioPath: audioPath,
      transcribedText: 'Matn tayyorlanmoqda...',
    );
  }

  /// Muvaffaqiyatli yakunlangan holat
  RecordingState copyWithCompleted(String text) {
    return RecordingState(
      status: RecordingStatus.completed,
      audioPath: audioPath,
      transcribedText: text,
    );
  }

  /// Xatolik holati
  RecordingState copyWithError(String error) {
    return RecordingState(
      status: RecordingStatus.error,
      audioPath: audioPath,
      transcribedText: error,
      errorMessage: error,
    );
  }

  /// Idle holatiga qaytish
  RecordingState copyWithIdle() {
    return RecordingState(
      status: RecordingStatus.idle,
      audioPath: audioPath,
      transcribedText: transcribedText,
    );
  }

  bool get isRecording => status == RecordingStatus.recording;
  bool get isProcessing => status == RecordingStatus.processing;
  bool get hasText => transcribedText.isNotEmpty;
}
