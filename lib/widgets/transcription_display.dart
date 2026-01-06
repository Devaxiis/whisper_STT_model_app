import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Transkriptsiya natijasini ko'rsatish widget
class TranscriptionDisplay extends StatelessWidget {
  final String text;
  final bool isProcessing;

  const TranscriptionDisplay({
    super.key,
    required this.text,
    this.isProcessing = false,
  });

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty && !isProcessing) {
      return const SizedBox.shrink();
    }

    if (isProcessing) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppConstants.defaultPadding),
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Expanded(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        decoration: BoxDecoration(
          color: AppConstants.containerBackgroundColor,
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          border: Border.all(
            color: AppConstants.containerBorderColor ?? Colors.grey,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                AppConstants.transcriptionLabel,
                style: TextStyle(
                  fontSize: AppConstants.titleFontSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              SelectableText(
                text,
                style: const TextStyle(fontSize: AppConstants.contentFontSize),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
