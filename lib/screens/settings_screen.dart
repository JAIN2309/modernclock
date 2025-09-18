import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/settings_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsController controller = Get.find();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(context, 'Appearance'),
            _buildAppearanceSection(controller),
            const SizedBox(height: 24),
            
            _buildSectionHeader(context, 'Time & Format'),
            _buildTimeFormatSection(controller),
            const SizedBox(height: 24),
            
            _buildSectionHeader(context, 'Notifications'),
            _buildNotificationSection(controller),
            const SizedBox(height: 24),
            
            _buildSectionHeader(context, 'Audio'),
            _buildAudioSection(controller),
            const SizedBox(height: 24),
            
            _buildSectionHeader(context, 'General'),
            _buildGeneralSection(controller),
            const SizedBox(height: 32),
            
            _buildResetButton(controller),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildAppearanceSection(SettingsController controller) {
    return Card(
      child: Column(
        children: [
          Obx(() => SwitchListTile(
            title: const Text('Dark Mode'),
            subtitle: const Text('Use dark theme'),
            value: controller.isDarkMode.value,
            onChanged: (_) => controller.toggleDarkMode(),
            secondary: Icon(
              controller.isDarkMode.value ? Icons.dark_mode : Icons.light_mode,
              color: Get.theme.colorScheme.primary,
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildTimeFormatSection(SettingsController controller) {
    return Card(
      child: Column(
        children: [
          Obx(() => SwitchListTile(
            title: const Text('24-Hour Format'),
            subtitle: const Text('Use 24-hour time format'),
            value: controller.is24HourFormat.value,
            onChanged: (_) => controller.toggle24HourFormat(),
            secondary: Icon(
              Icons.access_time,
              color: Get.theme.colorScheme.primary,
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildNotificationSection(SettingsController controller) {
    return Card(
      child: Column(
        children: [
          Obx(() => SwitchListTile(
            title: const Text('Vibration'),
            subtitle: const Text('Vibrate for alarms and timers'),
            value: controller.enableVibration.value,
            onChanged: (_) => controller.toggleVibration(),
            secondary: Icon(
              Icons.vibration,
              color: Get.theme.colorScheme.primary,
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildAudioSection(SettingsController controller) {
    return Card(
      child: Column(
        children: [
          Obx(() => SwitchListTile(
            title: const Text('Sound Effects'),
            subtitle: const Text('Play sounds for alarms and timers'),
            value: controller.enableSounds.value,
            onChanged: (_) => controller.toggleSounds(),
            secondary: Icon(
              controller.enableSounds.value ? Icons.volume_up : Icons.volume_off,
              color: Get.theme.colorScheme.primary,
            ),
          )),
          const Divider(height: 1),
          Obx(() => ListTile(
            title: const Text('Alarm Volume'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Slider(
                  value: controller.alarmVolume.value,
                  onChanged: controller.enableSounds.value 
                      ? controller.updateAlarmVolume 
                      : null,
                  divisions: 10,
                  label: '${(controller.alarmVolume.value * 100).round()}%',
                ),
              ],
            ),
            leading: Icon(
              Icons.volume_up,
              color: Get.theme.colorScheme.primary,
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildGeneralSection(SettingsController controller) {
    return Card(
      child: Column(
        children: [
          ListTile(
            title: const Text('Language'),
            subtitle: Obx(() => Text(controller.selectedLanguage.value)),
            leading: Icon(
              Icons.language,
              color: Get.theme.colorScheme.primary,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showLanguageDialog(controller),
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('About'),
            subtitle: const Text('Version 1.0.0'),
            leading: Icon(
              Icons.info_outline,
              color: Get.theme.colorScheme.primary,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showAboutDialog(),
          ),
        ],
      ),
    );
  }

  Widget _buildResetButton(SettingsController controller) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: controller.resetSettings,
        icon: const Icon(Icons.restore),
        label: const Text('Reset to Defaults'),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          side: BorderSide(color: Get.theme.colorScheme.error),
          foregroundColor: Get.theme.colorScheme.error,
        ),
      ),
    );
  }

  void _showLanguageDialog(SettingsController controller) {
    final languages = ['English', 'Spanish', 'French', 'German', 'Italian', 'Portuguese'];
    
    Get.dialog(
      AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: languages.map((language) {
            return Obx(() => RadioListTile<String>(
              title: Text(language),
              value: language,
              groupValue: controller.selectedLanguage.value,
              onChanged: (value) {
                if (value != null) {
                  controller.updateLanguage(value);
                  Get.back();
                }
              },
            ));
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('About Modern Clock'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Modern Clock v1.0.0'),
            SizedBox(height: 8),
            Text('A comprehensive alarm clock app with:'),
            SizedBox(height: 8),
            Text('• Multiple alarms with custom sounds'),
            Text('• World clock with multiple timezones'),
            Text('• Stopwatch with lap timing'),
            Text('• Countdown timers'),
            Text('• Beautiful Material 3 design'),
            SizedBox(height: 16),
            Text('Built with Flutter & GetX'),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Get.back(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
