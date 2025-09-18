import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/alarm_sound_service.dart';

class AlarmSoundSelectionScreen extends StatefulWidget {
  final String currentSoundPath;

  const AlarmSoundSelectionScreen({
    super.key,
    required this.currentSoundPath,
  });

  @override
  State<AlarmSoundSelectionScreen> createState() => _AlarmSoundSelectionScreenState();
}

class _AlarmSoundSelectionScreenState extends State<AlarmSoundSelectionScreen> {
  late String _selectedSoundPath;
  final AlarmSoundService _soundService = AlarmSoundService();

  @override
  void initState() {
    super.initState();
    _selectedSoundPath = widget.currentSoundPath;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alarm Sound'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: _selectedSoundPath),
            child: const Text('Save'),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: AlarmSoundService.availableSounds.length,
        itemBuilder: (context, index) {
          final sound = AlarmSoundService.availableSounds[index];
          final isSelected = _selectedSoundPath == sound.path;
          
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(sound.name),
              subtitle: Text(_getSoundDescription(sound.id)),
              leading: CircleAvatar(
                backgroundColor: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.surfaceVariant,
                child: Icon(
                  _getSoundIcon(sound.id),
                  color: isSelected
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.play_arrow),
                    onPressed: () => _previewSound(sound.path),
                    tooltip: 'Preview',
                  ),
                  Radio<String>(
                    value: sound.path,
                    groupValue: _selectedSoundPath,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedSoundPath = value;
                        });
                      }
                    },
                  ),
                ],
              ),
              onTap: () {
                setState(() {
                  _selectedSoundPath = sound.path;
                });
              },
            ),
          );
        },
      ),
    );
  }

  void _previewSound(String soundPath) {
    _soundService.previewSound(soundPath);
    
    // Show preview feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Playing preview...'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  String _getSoundDescription(String soundId) {
    switch (soundId) {
      case 'default_alarm':
        return 'Classic alarm sound';
      case 'gentle_chime':
        return 'Soft and pleasant wake-up tone';
      case 'classic_bell':
        return 'Traditional alarm bell';
      case 'digital_beep':
        return 'Modern digital alarm sound';
      default:
        return 'Alarm sound';
    }
  }

  IconData _getSoundIcon(String soundId) {
    switch (soundId) {
      case 'default_alarm':
        return Icons.alarm;
      case 'gentle_chime':
        return Icons.music_note;
      case 'classic_bell':
        return Icons.notifications;
      case 'digital_beep':
        return Icons.volume_up;
      default:
        return Icons.audiotrack;
    }
  }
}
