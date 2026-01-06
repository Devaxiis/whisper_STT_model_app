import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../utils/constants.dart';

/// Audio yozuvni ko'rish va tasdiqlash uchun bottom sheet
class AudioPreviewSheet extends StatefulWidget {
  final String audioPath;
  final VoidCallback onSend;
  final VoidCallback onDelete;

  const AudioPreviewSheet({
    super.key,
    required this.audioPath,
    required this.onSend,
    required this.onDelete,
  });

  @override
  State<AudioPreviewSheet> createState() => _AudioPreviewSheetState();
}

class _AudioPreviewSheetState extends State<AudioPreviewSheet> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _initAudioPlayer();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  /// Audio playerni sozlash
  Future<void> _initAudioPlayer() async {
    try {
      // Davomiylikni olish
      _audioPlayer.onDurationChanged.listen((duration) {
        if (mounted) {
          setState(() {
            _duration = duration;
          });
        }
      });

      // Pozitsiyani kuzatish
      _audioPlayer.onPositionChanged.listen((position) {
        if (mounted) {
          setState(() {
            _position = position;
          });
        }
      });

      // Tugaganini kuzatish
      _audioPlayer.onPlayerComplete.listen((_) {
        if (mounted) {
          setState(() {
            _isPlaying = false;
            _position = _duration; // Oxirgi pozitsiyani ko'rsatish
          });
        }
      });

      // Audio faylni yuklash va davomiylikni olish
      await _audioPlayer.setSourceDeviceFile(widget.audioPath);
    } catch (e) {
      debugPrint('Audio yuklashda xatolik: $e');
    }
  }

  /// Audio ijro qilish/to'xtatish
  Future<void> _togglePlayPause() async {
    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
        setState(() {
          _isPlaying = false;
        });
      } else {
        // Agar position 0 bo'lsa yoki tugagan bo'lsa, boshidan boshlash
        if (_position >= _duration && _duration.inSeconds > 0) {
          await _audioPlayer.seek(Duration.zero);
        }
        await _audioPlayer.play(DeviceFileSource(widget.audioPath));
        setState(() {
          _isPlaying = true;
        });
      }
    } catch (e) {
      debugPrint('Audio ijro qilishda xatolik: $e');
    }
  }

  /// Vaqtni formatlash (mm:ss)
  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Sarlavha
          const Text(
            '🎤 Audio yozuv',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Audioni tinglang va tasdiqlang',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 30),

          // Audio player
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                // Play/Pause tugmasi
                GestureDetector(
                  onTap: _togglePlayPause,
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: AppConstants.idleColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppConstants.idleColor.withOpacity(0.3),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      _isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Progress slider
                SliderTheme(
                  data: SliderThemeData(
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 8,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 16,
                    ),
                    activeTrackColor: AppConstants.idleColor,
                    inactiveTrackColor: Colors.grey[300],
                    thumbColor: AppConstants.idleColor,
                    overlayColor: AppConstants.idleColor.withOpacity(0.2),
                  ),
                  child: Slider(
                    value: _duration.inSeconds > 0
                        ? _position.inSeconds.toDouble().clamp(
                            0.0,
                            _duration.inSeconds.toDouble(),
                          )
                        : 0.0,
                    max: _duration.inSeconds > 0
                        ? _duration.inSeconds.toDouble()
                        : 1.0,
                    onChanged: (value) async {
                      final newPosition = Duration(seconds: value.toInt());
                      await _audioPlayer.seek(newPosition);
                      setState(() {
                        _position = newPosition;
                      });
                    },
                  ),
                ),

                // Vaqt ko'rsatish
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatDuration(_position),
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      Text(
                        _formatDuration(_duration),
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),

          // Tugmalar
          Row(
            children: [
              // Delete tugmasi
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    _audioPlayer.stop();
                    widget.onDelete();
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('O\'chirish'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Send tugmasi
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () {
                    _audioPlayer.stop();
                    widget.onSend();
                  },
                  icon: const Icon(Icons.send),
                  label: const Text('Yuborish'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.idleColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}
