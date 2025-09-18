import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsController extends GetxController {
  final RxBool isDarkMode = false.obs;
  final RxBool is24HourFormat = false.obs;
  final RxBool enableVibration = true.obs;
  final RxBool enableSounds = true.obs;
  final RxDouble alarmVolume = 0.8.obs;
  final RxString selectedLanguage = 'English'.obs;
  
  late SharedPreferences _prefs;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      
      isDarkMode.value = _prefs.getBool('isDarkMode') ?? false;
      is24HourFormat.value = _prefs.getBool('is24HourFormat') ?? false;
      enableVibration.value = _prefs.getBool('enableVibration') ?? true;
      enableSounds.value = _prefs.getBool('enableSounds') ?? true;
      alarmVolume.value = _prefs.getDouble('alarmVolume') ?? 0.8;
      selectedLanguage.value = _prefs.getString('selectedLanguage') ?? 'English';
      
      // Apply theme immediately
      _updateTheme();
    } catch (e) {
      print('Error loading settings: $e');
    }
  }

  Future<void> _saveSettings() async {
    try {
      await _prefs.setBool('isDarkMode', isDarkMode.value);
      await _prefs.setBool('is24HourFormat', is24HourFormat.value);
      await _prefs.setBool('enableVibration', enableVibration.value);
      await _prefs.setBool('enableSounds', enableSounds.value);
      await _prefs.setDouble('alarmVolume', alarmVolume.value);
      await _prefs.setString('selectedLanguage', selectedLanguage.value);
    } catch (e) {
      print('Error saving settings: $e');
    }
  }

  void toggleDarkMode() {
    isDarkMode.value = !isDarkMode.value;
    _updateTheme();
    _saveSettings();
    
    Get.snackbar(
      'Theme Changed',
      isDarkMode.value ? 'Dark mode enabled' : 'Light mode enabled',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme.colorScheme.inverseSurface,
      colorText: Get.theme.colorScheme.onInverseSurface,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
      icon: Icon(
        isDarkMode.value ? Icons.dark_mode : Icons.light_mode,
        color: Get.theme.colorScheme.onInverseSurface,
      ),
    );
  }

  void toggle24HourFormat() {
    is24HourFormat.value = !is24HourFormat.value;
    _saveSettings();
    
    Get.snackbar(
      'Time Format Changed',
      is24HourFormat.value ? '24-hour format enabled' : '12-hour format enabled',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme.colorScheme.primaryContainer,
      colorText: Get.theme.colorScheme.onPrimaryContainer,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
    );
  }

  void toggleVibration() {
    enableVibration.value = !enableVibration.value;
    _saveSettings();
  }

  void toggleSounds() {
    enableSounds.value = !enableSounds.value;
    _saveSettings();
  }

  void updateAlarmVolume(double volume) {
    alarmVolume.value = volume;
    _saveSettings();
  }

  void updateLanguage(String language) {
    selectedLanguage.value = language;
    _saveSettings();
  }

  void _updateTheme() {
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
  }

  void resetSettings() {
    Get.dialog(
      AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text('Are you sure you want to reset all settings to default?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Get.back();
              _resetToDefaults();
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _resetToDefaults() {
    isDarkMode.value = false;
    is24HourFormat.value = false;
    enableVibration.value = true;
    enableSounds.value = true;
    alarmVolume.value = 0.8;
    selectedLanguage.value = 'English';
    
    _updateTheme();
    _saveSettings();
    
    Get.snackbar(
      'Settings Reset',
      'All settings have been reset to default',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme.colorScheme.secondaryContainer,
      colorText: Get.theme.colorScheme.onSecondaryContainer,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
    );
  }
}
