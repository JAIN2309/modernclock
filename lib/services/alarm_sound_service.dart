import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class AlarmSoundService {
  static final AlarmSoundService _instance = AlarmSoundService._internal();
  factory AlarmSoundService() => _instance;
  AlarmSoundService._internal();

  late AudioPlayer _audioPlayer;
  bool _isPlaying = false;

  static const List<AlarmSound> availableSounds = [
    AlarmSound(
      id: 'default_alarm',
      name: 'Default Alarm',
      path: 'sounds/default_alarm.mp3',
    ),
    AlarmSound(
      id: 'gentle_chime',
      name: 'Gentle Chime',
      path: 'sounds/gentle_chime.mp3',
    ),
    AlarmSound(
      id: 'classic_bell',
      name: 'Classic Bell',
      path: 'sounds/classic_bell.mp3',
    ),
    AlarmSound(
      id: 'digital_beep',
      name: 'Digital Beep',
      path: 'sounds/digital_beep.mp3',
    ),
  ];

  void initialize() {
    _audioPlayer = AudioPlayer();
  }

  Future<void> playAlarmSound(String soundPath, {bool loop = true}) async {
    try {
      if (_isPlaying) {
        await stopAlarmSound();
      }

      await _audioPlayer.play(
        AssetSource(soundPath),
        mode: loop ? PlayerMode.mediaPlayer : PlayerMode.lowLatency,
      );

      if (loop) {
        await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      }

      _isPlaying = true;

      // Vibrate if supported
      try {
        await HapticFeedback.heavyImpact();
        // Repeat vibration for alarm
        Future.delayed(const Duration(milliseconds: 500), () {
          if (_isPlaying) {
            HapticFeedback.heavyImpact();
          }
        });
      } catch (e) {
        print('Vibration not supported: $e');
      }
    } catch (e) {
      print('Error playing alarm sound: $e');
      // Fallback to system notification sound
      try {
        await HapticFeedback.heavyImpact();
      } catch (e) {
        print('Fallback vibration failed: $e');
      }
    }
  }

  Future<void> stopAlarmSound() async {
    try {
      await _audioPlayer.stop();
      _isPlaying = false;
    } catch (e) {
      print('Error stopping alarm sound: $e');
    }
  }

  Future<void> pauseAlarmSound() async {
    try {
      await _audioPlayer.pause();
      _isPlaying = false;
    } catch (e) {
      print('Error pausing alarm sound: $e');
    }
  }

  Future<void> resumeAlarmSound() async {
    try {
      await _audioPlayer.resume();
      _isPlaying = true;
    } catch (e) {
      print('Error resuming alarm sound: $e');
    }
  }

  Future<void> previewSound(String soundPath) async {
    try {
      final previewPlayer = AudioPlayer();
      await previewPlayer.play(AssetSource(soundPath));
      
      // Stop preview after 3 seconds
      Future.delayed(const Duration(seconds: 3), () {
        previewPlayer.stop();
        previewPlayer.dispose();
      });
    } catch (e) {
      print('Error previewing sound: $e');
    }
  }

  bool get isPlaying => _isPlaying;

  void dispose() {
    _audioPlayer.dispose();
  }

  static AlarmSound getSoundById(String id) {
    return availableSounds.firstWhere(
      (sound) => sound.id == id,
      orElse: () => availableSounds.first,
    );
  }

  static AlarmSound getSoundByPath(String path) {
    return availableSounds.firstWhere(
      (sound) => sound.path == path,
      orElse: () => availableSounds.first,
    );
  }
}

class AlarmSound {
  final String id;
  final String name;
  final String path;

  const AlarmSound({
    required this.id,
    required this.name,
    required this.path,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'path': path,
    };
  }

  factory AlarmSound.fromJson(Map<String, dynamic> json) {
    return AlarmSound(
      id: json['id'],
      name: json['name'],
      path: json['path'],
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AlarmSound && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
