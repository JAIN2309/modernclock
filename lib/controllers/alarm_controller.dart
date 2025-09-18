import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:system_alert_window/system_alert_window.dart';
import '../models/alarm_model.dart';
import '../services/notification_service.dart';
import '../services/background_service.dart';
import '../services/alarm_sound_service.dart';
import '../screens/alarm_overlay_screen.dart';
import '../utils/snackbar_utils.dart';

class AlarmController extends GetxController {
  final RxList<AlarmModel> alarms = <AlarmModel>[].obs;
  final RxBool isLoading = false.obs;
  late SharedPreferences _prefs;
  late NotificationService _notificationService;
  late AlarmSoundService _soundService;
  Timer? _alarmCheckTimer;
  ReceivePort? _backgroundPort;

  @override
  void onInit() {
    super.onInit();
    _soundService = AlarmSoundService();
    _soundService.initialize();
    _notificationService = NotificationService();
    _initializeController();
    _setupBackgroundListener();
  }

  @override
  void onClose() {
    _alarmCheckTimer?.cancel();
    _backgroundPort?.close();
    _soundService.dispose();
    BackgroundService.stopAlarmChecker();
    super.onClose();
  }

  Future<void> _initializeController() async {
    isLoading.value = true;
    try {
      _prefs = await SharedPreferences.getInstance();
      await _notificationService.initialize();
      await _requestPermissions();
      await _loadAlarms();
      _startAlarmChecker();
    } catch (e) {
      Get.snackbar('Error', 'Failed to initialize alarm controller: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _setupBackgroundListener() {
    // Skip isolate setup on web platform
    if (kIsWeb) {
      print('Background listener not available on web platform');
      return;
    }
    
    try {
      _backgroundPort = ReceivePort();
      IsolateNameServer.registerPortWithName(
        _backgroundPort!.sendPort,
        'alarm_isolate_port',
      );
      
      _backgroundPort!.listen((dynamic data) {
        if (data is Map<String, dynamic> && data['type'] == 'alarm_triggered') {
          final alarmData = data['alarm'] as Map<String, dynamic>;
          final alarm = AlarmModel.fromJson(alarmData);
          _showAlarmOverlay(alarm);
        }
      });
    } catch (e) {
      print('Failed to setup background listener: $e');
    }
  }

  Future<void> _requestPermissions() async {
    // Skip permission requests on web platform
    if (kIsWeb) {
      print('Permission requests not needed on web platform');
      return;
    }
    
    try {
      // Request notification permission
      await Permission.notification.request();
      
      // Request exact alarm permission for Android 12+
      if (GetPlatform.isAndroid) {
        await Permission.scheduleExactAlarm.request();
        
        // Request system alert window permission for overlay
        await SystemAlertWindow.requestPermissions();
      }
      
      // Request other permissions
      await Permission.ignoreBatteryOptimizations.request();
    } catch (e) {
      print('Permission request failed: $e');
    }
  }

  Future<void> _loadAlarms() async {
    try {
      final alarmsJson = _prefs.getStringList('alarms') ?? [];
      final loadedAlarms = alarmsJson
          .map((json) => AlarmModel.fromJson(jsonDecode(json)))
          .toList();
      alarms.assignAll(loadedAlarms);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load alarms: $e');
    }
  }

  Future<void> _saveAlarms() async {
    try {
      final alarmsJson = alarms
          .map((alarm) => jsonEncode(alarm.toJson()))
          .toList();
      await _prefs.setStringList('alarms', alarmsJson);
    } catch (e) {
      Get.snackbar('Error', 'Failed to save alarms: $e');
    }
  }

  Future<void> addAlarm(AlarmModel alarm) async {
    try {
      alarms.add(alarm);
      await _saveAlarms();
      await _scheduleAlarmNotification(alarm);
      
      // Only schedule background check on mobile platforms
      if (!kIsWeb) {
        try {
          BackgroundService.scheduleAlarmCheck(alarm.time, alarm.id);
        } catch (e) {
          print('Background scheduling failed: $e');
        }
      }
      
      SnackbarUtils.showSuccess(
        'Alarm Added',
        'Alarm set for ${alarm.formattedTime}',
        icon: Icons.alarm_add,
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to add alarm: $e');
    }
  }

  Future<void> updateAlarm(AlarmModel updatedAlarm) async {
    try {
      final index = alarms.indexWhere((alarm) => alarm.id == updatedAlarm.id);
      if (index != -1) {
        // Cancel old notification and background task
        await _notificationService.cancelNotification(int.parse(updatedAlarm.id));
        
        if (!kIsWeb) {
          try {
            BackgroundService.cancelAlarmCheck(updatedAlarm.id);
          } catch (e) {
            print('Background cancel failed: $e');
          }
        }
        
        alarms[index] = updatedAlarm;
        await _saveAlarms();
        
        // Schedule new notification if enabled
        if (updatedAlarm.isEnabled) {
          await _scheduleAlarmNotification(updatedAlarm);
          
          if (!kIsWeb) {
            try {
              BackgroundService.scheduleAlarmCheck(updatedAlarm.time, updatedAlarm.id);
            } catch (e) {
              print('Background scheduling failed: $e');
            }
          }
        }
        
        SnackbarUtils.showSuccess(
          'Alarm Updated',
          'Changes saved for ${updatedAlarm.formattedTime}',
          icon: Icons.edit,
        );
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to update alarm: $e');
    }
  }

  Future<void> deleteAlarm(String alarmId) async {
    try {
      await _notificationService.cancelNotification(int.parse(alarmId));
      
      if (!kIsWeb) {
        try {
          BackgroundService.cancelAlarmCheck(alarmId);
        } catch (e) {
          print('Background cancel failed: $e');
        }
      }
      
      alarms.removeWhere((alarm) => alarm.id == alarmId);
      await _saveAlarms();
      SnackbarUtils.showInfo(
        'Alarm Deleted',
        'Alarm has been removed',
        icon: Icons.delete,
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete alarm: $e');
    }
  }

  Future<void> toggleAlarm(String alarmId) async {
    try {
      final index = alarms.indexWhere((alarm) => alarm.id == alarmId);
      if (index != -1) {
        final alarm = alarms[index];
        final updatedAlarm = alarm.copyWith(isEnabled: !alarm.isEnabled);
        
        if (updatedAlarm.isEnabled) {
          await _scheduleAlarmNotification(updatedAlarm);
        } else {
          await _notificationService.cancelNotification(int.parse(alarmId));
        }
        
        alarms[index] = updatedAlarm;
        await _saveAlarms();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to toggle alarm: $e');
    }
  }

  Future<void> _scheduleAlarmNotification(AlarmModel alarm) async {
    if (!alarm.isEnabled) return;

    try {
      await _notificationService.scheduleAlarmNotification(
        id: int.parse(alarm.id),
        title: alarm.title,
        body: 'Alarm: ${alarm.formattedTime}',
        scheduledTime: alarm.time,
        repeatDays: alarm.repeatDays,
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to schedule alarm notification: $e');
    }
  }

  void _startAlarmChecker() {
    _alarmCheckTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _checkForTriggeredAlarms();
    });
  }

  void _checkForTriggeredAlarms() {
    final now = DateTime.now();
    
    for (final alarm in alarms) {
      if (!alarm.isEnabled) continue;
      
      final alarmTime = DateTime(
        now.year,
        now.month,
        now.day,
        alarm.time.hour,
        alarm.time.minute,
      );
      
      // Check if alarm should trigger
      if (_shouldTriggerAlarm(alarm, now, alarmTime)) {
        _triggerAlarm(alarm);
      }
    }
  }

  bool _shouldTriggerAlarm(AlarmModel alarm, DateTime now, DateTime alarmTime) {
    // Check if current time matches alarm time (within 1 minute)
    final timeDiff = now.difference(alarmTime).abs();
    if (timeDiff.inMinutes > 1) return false;
    
    // If no repeat days, only trigger once
    if (alarm.repeatDays.isEmpty) {
      return alarmTime.isAfter(now.subtract(const Duration(minutes: 1))) &&
             alarmTime.isBefore(now.add(const Duration(minutes: 1)));
    }
    
    // Check if current day is in repeat days (1=Monday, 7=Sunday)
    final currentWeekday = now.weekday;
    return alarm.repeatDays.contains(currentWeekday);
  }

  Future<void> _triggerAlarm(AlarmModel alarm) async {
    try {
      _showAlarmOverlay(alarm);
    } catch (e) {
      Get.snackbar('Error', 'Failed to trigger alarm: $e');
    }
  }

  void _showAlarmOverlay(AlarmModel alarm) {
    // Show full-screen alarm overlay
    Get.to(
      () => AlarmOverlayScreen(alarm: alarm),
      fullscreenDialog: true,
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 500),
    );
  }

  Future<void> snoozeAlarm(AlarmModel alarm) async {
    try {
      // Schedule snooze
      final snoozeTime = DateTime.now().add(Duration(minutes: alarm.snoozeMinutes));
      final snoozeAlarm = alarm.copyWith(
        id: '${alarm.id}_snooze_${DateTime.now().millisecondsSinceEpoch}',
        time: snoozeTime,
      );
      
      await _scheduleAlarmNotification(snoozeAlarm);
      
      if (!kIsWeb) {
        try {
          BackgroundService.scheduleAlarmCheck(snoozeTime, snoozeAlarm.id);
        } catch (e) {
          print('Background snooze scheduling failed: $e');
        }
      }
      
      Get.snackbar('Snoozed', 'Alarm snoozed for ${alarm.snoozeMinutes} minutes');
    } catch (e) {
      Get.snackbar('Error', 'Failed to snooze alarm: $e');
    }
  }

  Future<void> dismissAlarm(AlarmModel alarm) async {
    try {
      // If it's a one-time alarm, disable it
      if (alarm.repeatDays.isEmpty) {
        await toggleAlarm(alarm.id);
      }
      Get.snackbar('Dismissed', 'Alarm dismissed');
    } catch (e) {
      Get.snackbar('Error', 'Failed to dismiss alarm: $e');
    }
  }

  List<AlarmModel> get enabledAlarms => 
      alarms.where((alarm) => alarm.isEnabled).toList();

  List<AlarmModel> get upcomingAlarms {
    final now = DateTime.now();
    return enabledAlarms.where((alarm) {
      final alarmTime = DateTime(
        now.year,
        now.month,
        now.day,
        alarm.time.hour,
        alarm.time.minute,
      );
      return alarmTime.isAfter(now) || alarm.repeatDays.isNotEmpty;
    }).toList()..sort((a, b) => a.time.compareTo(b.time));
  }

  String generateAlarmId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}
