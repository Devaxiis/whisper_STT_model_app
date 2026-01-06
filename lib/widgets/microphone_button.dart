import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Mikrofon tugmasi widget
class MicrophoneButton extends StatelessWidget {
  final bool isRecording;
  final bool isProcessing;
  final VoidCallback onPressed;

  const MicrophoneButton({
    super.key,
    required this.isRecording,
    required this.isProcessing,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Mikrofon ikonkasi
        _buildMicrophoneIcon(),
        const SizedBox(height: 40),
        // Tugma
        _buildButton(),
      ],
    );
  }

  Widget _buildMicrophoneIcon() {
    return Container(
      width: AppConstants.microphoneIconSize,
      height: AppConstants.microphoneIconSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isRecording
            ? AppConstants.recordingColor
            : AppConstants.idleColor,
        boxShadow: [
          BoxShadow(
            color:
                (isRecording
                        ? AppConstants.recordingColor
                        : AppConstants.idleColor)
                    .withOpacity(0.3),
            blurRadius: AppConstants.shadowBlurRadius,
            spreadRadius: AppConstants.shadowSpreadRadius,
          ),
        ],
      ),
      child: Icon(
        isRecording ? Icons.mic : Icons.mic_none,
        size: AppConstants.microphoneInnerIconSize,
        color: Colors.white,
      ),
    );
  }

  Widget _buildButton() {
    return ElevatedButton.icon(
      onPressed: isProcessing ? null : onPressed,
      icon: Icon(isRecording ? Icons.stop : Icons.mic),
      label: Text(
        isRecording
            ? AppConstants.stopRecordingText
            : AppConstants.startRecordingText,
      ),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.buttonPaddingHorizontal,
          vertical: AppConstants.buttonPaddingVertical,
        ),
        textStyle: const TextStyle(fontSize: AppConstants.buttonFontSize),
      ),
    );
  }
}
