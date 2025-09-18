import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/timer_controller.dart';

class AddTimerScreen extends StatefulWidget {
  const AddTimerScreen({super.key});

  @override
  State<AddTimerScreen> createState() => _AddTimerScreenState();
}

class _AddTimerScreenState extends State<AddTimerScreen> {
  late TextEditingController _titleController;
  int _hours = 0;
  int _minutes = 5;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: 'Custom Timer');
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
        title: const Text('Create Timer'),
        actions: [
          TextButton(
            onPressed: _saveTimer,
            child: const Text('Save'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitleField(),
            const SizedBox(height: 32),
            _buildTimeSelector(),
            const SizedBox(height: 32),
            _buildPresetButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Timer Name',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(
            hintText: 'Enter timer name',
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Duration',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  _formatDuration(),
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.w300,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildTimePicker('Hours', _hours, (value) {
                      setState(() {
                        _hours = value;
                      });
                    }, 0, 23),
                    _buildTimePicker('Minutes', _minutes, (value) {
                      setState(() {
                        _minutes = value;
                      });
                    }, 0, 59),
                    _buildTimePicker('Seconds', _seconds, (value) {
                      setState(() {
                        _seconds = value;
                      });
                    }, 0, 59),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimePicker(
    String label,
    int value,
    Function(int) onChanged,
    int min,
    int max,
  ) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Container(
          width: 80,
          height: 50,
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).colorScheme.outline),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              value.toString().padLeft(2, '0'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: value > min
                  ? () => onChanged(value - 1)
                  : null,
              icon: const Icon(Icons.remove),
            ),
            IconButton(
              onPressed: value < max
                  ? () => onChanged(value + 1)
                  : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPresetButtons() {
    final presets = [
      {'label': '1 min', 'minutes': 1},
      {'label': '2 min', 'minutes': 2},
      {'label': '5 min', 'minutes': 5},
      {'label': '10 min', 'minutes': 10},
      {'label': '15 min', 'minutes': 15},
      {'label': '30 min', 'minutes': 30},
      {'label': '45 min', 'minutes': 45},
      {'label': '1 hour', 'hours': 1},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Presets',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: presets.map((preset) {
            return FilterChip(
              label: Text(preset['label'] as String),
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _hours = preset['hours'] as int? ?? 0;
                    _minutes = preset['minutes'] as int? ?? 0;
                    _seconds = 0;
                  });
                }
              },
              selected: false,
            );
          }).toList(),
        ),
      ],
    );
  }

  String _formatDuration() {
    if (_hours > 0) {
      return '${_hours.toString().padLeft(2, '0')}:'
             '${_minutes.toString().padLeft(2, '0')}:'
             '${_seconds.toString().padLeft(2, '0')}';
    } else {
      return '${_minutes.toString().padLeft(2, '0')}:'
             '${_seconds.toString().padLeft(2, '0')}';
    }
  }

  void _saveTimer() {
    if (_titleController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter a timer name');
      return;
    }

    final duration = Duration(
      hours: _hours,
      minutes: _minutes,
      seconds: _seconds,
    );

    if (duration.inSeconds == 0) {
      Get.snackbar('Error', 'Please set a valid duration');
      return;
    }

    Get.find<TimerController>().createTimer(
      title: _titleController.text.trim(),
      duration: duration,
    );

    Get.back();
  }
}
