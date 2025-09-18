import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/alarm_controller.dart';
import '../models/alarm_model.dart';
import '../widgets/alarm_card.dart';
import 'add_alarm_screen.dart';

class AlarmScreen extends StatelessWidget {
  const AlarmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AlarmController controller = Get.find();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alarms'),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () => _showMoreOptions(context),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.alarms.isEmpty) {
          return _buildEmptyState(context);
        }

        return RefreshIndicator(
          onRefresh: () async {
            // Refresh alarms if needed
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.alarms.length,
            itemBuilder: (context, index) {
              final alarm = controller.alarms[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AlarmCard(
                  alarm: alarm,
                  onToggle: () => controller.toggleAlarm(alarm.id),
                  onEdit: () => _editAlarm(context, alarm),
                  onDelete: () => _deleteAlarm(context, alarm),
                ),
              );
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addAlarm(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.alarm_off,
            size: 120,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 24),
          Text(
            'No alarms set',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to add your first alarm',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: () => _addAlarm(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Alarm'),
          ),
        ],
      ),
    );
  }

  void _addAlarm(BuildContext context) {
    Get.to(() => const AddAlarmScreen());
  }

  void _editAlarm(BuildContext context, AlarmModel alarm) {
    Get.to(() => AddAlarmScreen(alarm: alarm));
  }

  void _deleteAlarm(BuildContext context, AlarmModel alarm) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Alarm'),
        content: Text('Are you sure you want to delete "${alarm.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Get.back();
              Get.find<AlarmController>().deleteAlarm(alarm.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.delete_sweep),
              title: const Text('Delete all alarms'),
              onTap: () => _deleteAllAlarms(context),
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Alarm settings'),
              onTap: () => _showAlarmSettings(context),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _deleteAllAlarms(BuildContext context) {
    Get.back(); // Close bottom sheet
    Get.dialog(
      AlertDialog(
        title: const Text('Delete All Alarms'),
        content: const Text('Are you sure you want to delete all alarms? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Get.back();
              final controller = Get.find<AlarmController>();
              for (final alarm in controller.alarms.toList()) {
                controller.deleteAlarm(alarm.id);
              }
              Get.snackbar('Success', 'All alarms deleted');
            },
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }

  void _showAlarmSettings(BuildContext context) {
    Get.back(); // Close bottom sheet
    Get.snackbar('Info', 'Alarm settings coming soon!');
  }
}
