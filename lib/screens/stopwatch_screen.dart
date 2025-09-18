import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/stopwatch_controller.dart';
import '../models/stopwatch_model.dart';

class StopwatchScreen extends StatelessWidget {
  const StopwatchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final StopwatchController controller = Get.find();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stopwatch'),
        actions: [
          Obx(() => controller.hasLaps
              ? IconButton(
                  icon: const Icon(Icons.clear_all),
                  onPressed: () => _clearLaps(context, controller),
                )
              : const SizedBox.shrink()),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: _buildStopwatchDisplay(context, controller),
          ),
          Expanded(
            flex: 3,
            child: _buildLapsList(context, controller),
          ),
          _buildControlButtons(context, controller),
        ],
      ),
    );
  }

  Widget _buildStopwatchDisplay(BuildContext context, StopwatchController controller) {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Obx(() => Text(
            controller.formattedTime,
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
              fontWeight: FontWeight.w300,
              fontSize: 64,
            ),
          )),
          const SizedBox(height: 16),
          Obx(() {
            if (!controller.hasLaps) return const SizedBox.shrink();
            
            return Text(
              controller.lapStatistics,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLapsList(BuildContext context, StopwatchController controller) {
    return Obx(() {
      if (!controller.hasLaps) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.flag_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.outline,
              ),
              const SizedBox(height: 16),
              Text(
                'No laps recorded',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Start the stopwatch and tap Lap to record times',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }

      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  'Laps',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                Text(
                  '${controller.laps.length} recorded',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: controller.laps.length,
              itemBuilder: (context, index) {
                final lap = controller.laps[index];
                final lapColor = controller.getLapColor(lap);
                final performance = controller.getLapPerformance(lap);
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: lapColor.withOpacity(0.1),
                      child: Text(
                        '${lap.lapNumber}',
                        style: TextStyle(
                          color: lapColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    title: Text(
                      lap.formattedLapTime,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: lapColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      'Total: ${lap.formattedTotalTime}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    trailing: performance.isNotEmpty
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: lapColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              performance,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: lapColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          )
                        : null,
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildControlButtons(BuildContext context, StopwatchController controller) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Obx(() {
        if (!controller.isRunning && !controller.isPaused) {
          // Initial state - only start button
          return Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: controller.startStopwatch,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Start'),
                  ),
                ),
              ),
            ],
          );
        }

        if (controller.isRunning && !controller.isPaused) {
          // Running state - lap and pause buttons
          return Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: controller.canLap ? controller.addLap : null,
                    icon: const Icon(Icons.flag),
                    label: const Text('Lap'),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: controller.pauseStopwatch,
                    icon: const Icon(Icons.pause),
                    label: const Text('Pause'),
                  ),
                ),
              ),
            ],
          );
        }

        // Paused state - reset and resume buttons
        return Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: () => _resetStopwatch(context, controller),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset'),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SizedBox(
                height: 56,
                child: FilledButton.icon(
                  onPressed: controller.startStopwatch,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Resume'),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  void _clearLaps(BuildContext context, StopwatchController controller) {
    Get.dialog(
      AlertDialog(
        title: const Text('Clear Laps'),
        content: const Text('Are you sure you want to clear all lap times?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Get.back();
              controller.clearLaps();
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _resetStopwatch(BuildContext context, StopwatchController controller) {
    if (controller.hasLaps) {
      Get.dialog(
        AlertDialog(
          title: const Text('Reset Stopwatch'),
          content: const Text('This will reset the stopwatch and clear all lap times. Continue?'),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Get.back();
                controller.resetStopwatch();
              },
              child: const Text('Reset'),
            ),
          ],
        ),
      );
    } else {
      controller.resetStopwatch();
    }
  }
}
