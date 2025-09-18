import 'dart:convert';
import 'dart:isolate';
import 'dart:ui';
import 'package:workmanager/workmanager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/alarm_model.dart';

class BackgroundService {
  static const String _alarmTaskName = 'alarm_check_task';
  static const String _isolatePortName = 'alarm_isolate_port';

  static void initialize() {
    Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false, // Set to false in production
    );
  }

  static void startAlarmChecker() {
    Workmanager().registerPeriodicTask(
      'alarm_checker',
      _alarmTaskName,
      frequency: const Duration(minutes: 15), // Minimum allowed frequency
      constraints: Constraints(
        networkType: NetworkType.not_required,
        requiresBatteryNotLow: false,
        requiresCharging: false,
        requiresDeviceIdle: false,
        requiresStorageNotLow: false,
      ),
    );
  }

  static void stopAlarmChecker() {
    Workmanager().cancelByUniqueName('alarm_checker');
  }

  static void scheduleAlarmCheck(DateTime alarmTime, String alarmId) {
    final now = DateTime.now();
    final delay = alarmTime.difference(now);
    
    if (delay.isNegative) return;

    Workmanager().registerOneOffTask(
      'alarm_$alarmId',
      'trigger_alarm',
      initialDelay: delay,
      inputData: {
        'alarmId': alarmId,
        'alarmTime': alarmTime.millisecondsSinceEpoch,
      },
    );
  }

  static void cancelAlarmCheck(String alarmId) {
    Workmanager().cancelByUniqueName('alarm_$alarmId');
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      switch (task) {
        case 'alarm_check_task':
          await _checkAlarms();
          break;
        case 'trigger_alarm':
          await _triggerAlarm(inputData);
          break;
      }
      return Future.value(true);
    } catch (e) {
      print('Background task error: $e');
      return Future.value(false);
    }
  });
}

Future<void> _checkAlarms() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final alarmsJson = prefs.getStringList('alarms') ?? [];
    
    if (alarmsJson.isEmpty) return;

    final now = DateTime.now();
    final alarms = alarmsJson
        .map((json) => AlarmModel.fromJson(jsonDecode(json)))
        .where((alarm) => alarm.isEnabled)
        .toList();

    for (final alarm in alarms) {
      if (_shouldTriggerAlarm(alarm, now)) {
        await _triggerAlarmNotification(alarm);
        await _sendAlarmToMainIsolate(alarm);
      }
    }
  } catch (e) {
    print('Error checking alarms: $e');
  }
}

Future<void> _triggerAlarm(Map<String, dynamic>? inputData) async {
  if (inputData == null) return;

  try {
    final alarmId = inputData['alarmId'] as String;
    final alarmTime = DateTime.fromMillisecondsSinceEpoch(
      inputData['alarmTime'] as int,
    );

    final prefs = await SharedPreferences.getInstance();
    final alarmsJson = prefs.getStringList('alarms') ?? [];
    
    final alarm = alarmsJson
        .map((json) => AlarmModel.fromJson(jsonDecode(json)))
        .firstWhere(
          (alarm) => alarm.id == alarmId,
          orElse: () => throw Exception('Alarm not found'),
        );

    if (alarm.isEnabled) {
      await _triggerAlarmNotification(alarm);
      await _sendAlarmToMainIsolate(alarm);
    }
  } catch (e) {
    print('Error triggering alarm: $e');
  }
}

bool _shouldTriggerAlarm(AlarmModel alarm, DateTime now) {
  final alarmTime = DateTime(
    now.year,
    now.month,
    now.day,
    alarm.time.hour,
    alarm.time.minute,
  );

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

Future<void> _triggerAlarmNotification(AlarmModel alarm) async {
  final notifications = FlutterLocalNotificationsPlugin();
  
  await notifications.initialize(
    const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    ),
  );

  const androidDetails = AndroidNotificationDetails(
    'alarm_channel',
    'Alarms',
    channelDescription: 'Alarm notifications',
    importance: Importance.max,
    priority: Priority.high,
    category: AndroidNotificationCategory.alarm,
    fullScreenIntent: true,
    playSound: true,
    sound: RawResourceAndroidNotificationSound('alarm_sound'),
    ongoing: true,
    autoCancel: false,
    actions: [
      AndroidNotificationAction(
        'snooze',
        'Snooze',
        showsUserInterface: true,
      ),
      AndroidNotificationAction(
        'dismiss',
        'Dismiss',
        showsUserInterface: true,
      ),
    ],
  );

  const iosDetails = DarwinNotificationDetails(
    categoryIdentifier: 'alarm_category',
    sound: 'alarm_sound.wav',
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
  );

  const notificationDetails = NotificationDetails(
    android: androidDetails,
    iOS: iosDetails,
  );

  await notifications.show(
    int.parse(alarm.id),
    alarm.title,
    'Alarm: ${alarm.formattedTime}',
    notificationDetails,
  );
}

Future<void> _sendAlarmToMainIsolate(AlarmModel alarm) async {
  try {
    const isolatePortName = 'alarm_isolate_port';
    final sendPort = IsolateNameServer.lookupPortByName(isolatePortName);
    sendPort?.send({
      'type': 'alarm_triggered',
      'alarm': alarm.toJson(),
    });
  } catch (e) {
    print('Error sending alarm to main isolate: $e');
  }
}
