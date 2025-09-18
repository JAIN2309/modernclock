import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/alarm_controller.dart';
import '../models/alarm_model.dart';
import '../services/alarm_sound_service.dart';
import 'alarm_sound_selection_screen.dart';

class AddAlarmScreen extends StatefulWidget {
  final AlarmModel? alarm;

  const AddAlarmScreen({super.key, this.alarm});

  @override
  State<AddAlarmScreen> createState() => _AddAlarmScreenState();
}

class _AddAlarmScreenState extends State<AddAlarmScreen> {
  late TimeOfDay _selectedTime;
  late TextEditingController _titleController;
  late List<int> _selectedDays;
  late int _snoozeMinutes;
  late bool _vibrate;
  late String _soundPath;

  final List<String> _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final List<int> _snoozeDurations = [1, 5, 10, 15, 30];

  @override
  void initState() {
    super.initState();
    
    if (widget.alarm != null) {
      _selectedTime = TimeOfDay.fromDateTime(widget.alarm!.time);
      _titleController = TextEditingController(text: widget.alarm!.title);
      _selectedDays = List.from(widget.alarm!.repeatDays);
      _snoozeMinutes = widget.alarm!.snoozeMinutes;
      _vibrate = widget.alarm!.vibrate;
      _soundPath = widget.alarm!.soundPath;
    } else {
      _selectedTime = TimeOfDay.now();
      _titleController = TextEditingController(text: 'Alarm');
      _selectedDays = [];
      _snoozeMinutes = 5;
      _vibrate = true;
      _soundPath = 'sounds/default_alarm.mp3';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.alarm != null ? 'Edit Alarm' : 'Add Alarm'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTimeSelector(),
            const SizedBox(height: 24),
            _buildTitleField(),
            const SizedBox(height: 24),
            _buildRepeatSection(),
            const SizedBox(height: 24),
            _buildSnoozeSection(),
            const SizedBox(height: 24),
            _buildVibrateSection(),
            const SizedBox(height: 24),
            _buildSoundSection(),
            const SizedBox(height: 32),
            if (widget.alarm != null)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _deleteAlarm,
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete Alarm'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                    side: BorderSide(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              ),
            const SizedBox(height: 100), // Space for bottom button
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton.icon(
              onPressed: _saveAlarm,
              icon: const Icon(Icons.save),
              label: Text(widget.alarm != null ? 'Update Alarm' : 'Save Alarm'),
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeSelector() {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: _selectTime,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.3),
              ],
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.access_time,
                    color: Theme.of(context).colorScheme.primary,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Alarm Time',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                _selectedTime.format(context),
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.w300,
                  fontSize: 72,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.touch_app,
                      size: 16,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Tap to change time',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Label',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(
            hintText: 'Enter alarm label',
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildRepeatSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Repeat',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: List.generate(7, (index) {
            final dayNumber = index + 1;
            final isSelected = _selectedDays.contains(dayNumber);
            
            return FilterChip(
              label: Text(_dayNames[index]),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedDays.add(dayNumber);
                  } else {
                    _selectedDays.remove(dayNumber);
                  }
                  _selectedDays.sort();
                });
              },
            );
          }),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedDays = [1, 2, 3, 4, 5]; // Weekdays
                });
              },
              child: const Text('Weekdays'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedDays = [6, 7]; // Weekends
                });
              },
              child: const Text('Weekends'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedDays = [1, 2, 3, 4, 5, 6, 7]; // Every day
                });
              },
              child: const Text('Every day'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSnoozeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Snooze Duration',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: _snoozeDurations.map((minutes) {
            final isSelected = _snoozeMinutes == minutes;
            
            return FilterChip(
              label: Text('${minutes}m'),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _snoozeMinutes = minutes;
                  });
                }
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildVibrateSection() {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Vibrate',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Switch(
          value: _vibrate,
          onChanged: (value) {
            setState(() {
              _vibrate = value;
            });
          },
        ),
      ],
    );
  }

  Widget _buildSoundSection() {
    final selectedSound = AlarmSoundService.getSoundByPath(_soundPath);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Alarm Sound',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: Icon(
              Icons.music_note,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: Text(selectedSound.name),
            subtitle: Text(_getSoundDescription(selectedSound.id)),
            trailing: const Icon(Icons.chevron_right),
            onTap: _selectSound,
          ),
        ),
      ],
    );
  }

  Future<void> _selectTime() async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
          child: child!,
        );
      },
    );

    if (time != null) {
      setState(() {
        _selectedTime = time;
      });
    }
  }

  void _saveAlarm() {
    if (_titleController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter an alarm label');
      return;
    }

    final now = DateTime.now();
    final alarmDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final alarm = AlarmModel(
      id: widget.alarm?.id ?? Get.find<AlarmController>().generateAlarmId(),
      title: _titleController.text.trim(),
      time: alarmDateTime,
      isEnabled: widget.alarm?.isEnabled ?? true,
      repeatDays: _selectedDays,
      snoozeMinutes: _snoozeMinutes,
      vibrate: _vibrate,
      soundPath: _soundPath,
    );

    final controller = Get.find<AlarmController>();
    
    if (widget.alarm != null) {
      controller.updateAlarm(alarm);
    } else {
      controller.addAlarm(alarm);
    }

    Get.back();
  }

  Future<void> _selectSound() async {
    final result = await Get.to<String>(
      () => AlarmSoundSelectionScreen(currentSoundPath: _soundPath),
    );
    
    if (result != null) {
      setState(() {
        _soundPath = result;
      });
    }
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

  void _deleteAlarm() {
    if (widget.alarm == null) return;

    Get.dialog(
      AlertDialog(
        title: const Text('Delete Alarm'),
        content: const Text('Are you sure you want to delete this alarm?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Get.back(); // Close dialog
              Get.find<AlarmController>().deleteAlarm(widget.alarm!.id);
              Get.back(); // Close add alarm screen
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
