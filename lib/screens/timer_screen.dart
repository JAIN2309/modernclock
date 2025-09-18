import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/timer_controller.dart';
import '../models/timer_model.dart';
import '../widgets/timer_card.dart';
import 'add_timer_screen.dart';

class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TimerController controller = Get.find();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Timer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_alarm),
            onPressed: () => _showAddTimerDialog(context),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return Column(
          children: [
            if (controller.hasActiveTimer) _buildActiveTimer(context, controller),
            _buildPresetTimers(context, controller),
            if (controller.customTimers.isNotEmpty) _buildCustomTimers(context, controller),
          ],
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => const AddTimerScreen()),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildActiveTimer(BuildContext context, TimerController controller) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Obx(() {
            final timer = controller.activeTimer.value!;
            
            return Column(
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.timer,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Active Timer',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  timer.formattedTime,
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.w300,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  timer.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: timer.progress,
                  backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (timer.isPaused)
                      FilledButton.icon(
                        onPressed: () => controller.resumeTimer(timer.id),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Resume'),
                      )
                    else
                      FilledButton.icon(
                        onPressed: () => controller.pauseTimer(timer.id),
                        icon: const Icon(Icons.pause),
                        label: const Text('Pause'),
                      ),
                    OutlinedButton.icon(
                      onPressed: () => controller.stopTimer(timer.id),
                      icon: const Icon(Icons.stop),
                      label: const Text('Stop'),
                    ),
                  ],
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildPresetTimers(BuildContext context, TimerController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            'Quick Timers',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: controller.presetTimers.length,
            itemBuilder: (context, index) {
              final preset = controller.presetTimers[index];
              return Container(
                width: 100,
                margin: const EdgeInsets.only(right: 12),
                child: Card(
                  child: InkWell(
                    onTap: () => _startPresetTimer(controller, preset),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            size: 32,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            preset.title,
                            style: Theme.of(context).textTheme.bodySmall,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCustomTimers(BuildContext context, TimerController controller) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Custom Timers',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: controller.customTimers.length,
              itemBuilder: (context, index) {
                final timer = controller.customTimers[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TimerCard(
                    timer: timer,
                    onStart: () => controller.startTimer(timer.id),
                    onPause: () => controller.pauseTimer(timer.id),
                    onResume: () => controller.resumeTimer(timer.id),
                    onStop: () => controller.stopTimer(timer.id),
                    onReset: () => controller.resetTimer(timer.id),
                    onDelete: () => _deleteTimer(context, controller, timer),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _startPresetTimer(TimerController controller, TimerModel preset) {
    Get.dialog(
      AlertDialog(
        title: Text('Start ${preset.title}?'),
        content: Text('This will start a ${preset.formattedDuration} timer.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Get.back();
              await controller.addPresetTimer(preset.duration);
              final timers = controller.customTimers;
              if (timers.isNotEmpty) {
                final newTimer = timers.last;
                controller.startTimer(newTimer.id);
              }
            },
            child: const Text('Start'),
          ),
        ],
      ),
    );
  }

  void _showAddTimerDialog(BuildContext context) {
    int hours = 0;
    int minutes = 5;
    int seconds = 0;
    final titleController = TextEditingController(text: 'Custom Timer');

    Get.dialog(
      AlertDialog(
        title: const Text('Quick Timer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Timer Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildTimeSelector(
                  context,
                  'Hours',
                  hours,
                  (value) => hours = value,
                  0,
                  23,
                ),
                _buildTimeSelector(
                  context,
                  'Minutes',
                  minutes,
                  (value) => minutes = value,
                  0,
                  59,
                ),
                _buildTimeSelector(
                  context,
                  'Seconds',
                  seconds,
                  (value) => seconds = value,
                  0,
                  59,
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final duration = Duration(
                hours: hours,
                minutes: minutes,
                seconds: seconds,
              );
              
              if (duration.inSeconds > 0) {
                Get.back();
                Get.find<TimerController>().createTimer(
                  title: titleController.text.trim(),
                  duration: duration,
                );
              } else {
                Get.snackbar('Error', 'Please set a valid duration');
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSelector(
    BuildContext context,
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
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Container(
          width: 60,
          height: 40,
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).colorScheme.outline),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              value.toString().padLeft(2, '0'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: value > min ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove),
              iconSize: 16,
            ),
            IconButton(
              onPressed: value < max ? () => onChanged(value + 1) : null,
              icon: const Icon(Icons.add),
              iconSize: 16,
            ),
          ],
        ),
      ],
    );
  }

  void _deleteTimer(BuildContext context, TimerController controller, TimerModel timer) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Timer'),
        content: Text('Are you sure you want to delete "${timer.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Get.back();
              controller.deleteTimer(timer.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
