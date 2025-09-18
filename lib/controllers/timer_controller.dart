import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/timer_model.dart';
import '../services/notification_service.dart';
import '../widgets/timer_completed_dialog.dart';

class TimerController extends GetxController {
  final RxList<TimerModel> timers = <TimerModel>[].obs;
  final Rx<TimerModel?> activeTimer = Rx<TimerModel?>(null);
  final RxBool isLoading = false.obs;
  late SharedPreferences _prefs;
  late NotificationService _notificationService;
  late AudioPlayer _audioPlayer;
  Timer? _timerUpdateTimer;

  @override
  void onInit() {
    super.onInit();
    _audioPlayer = AudioPlayer();
    _notificationService = NotificationService();
    _initializeController();
  }

  @override
  void onClose() {
    _timerUpdateTimer?.cancel();
    _audioPlayer.dispose();
    super.onClose();
  }

  Future<void> _initializeController() async {
    isLoading.value = true;
    try {
      _prefs = await SharedPreferences.getInstance();
      await _loadTimers();
      _startTimerUpdater();
    } catch (e) {
      Get.snackbar('Error', 'Failed to initialize timer controller: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _startTimerUpdater() {
    _timerUpdateTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      _updateActiveTimer();
    });
  }

  void _updateActiveTimer() {
    if (activeTimer.value == null || !activeTimer.value!.isActive) return;

    final timer = activeTimer.value!;
    final now = DateTime.now();
    
    if (timer.startTime == null) return;

    final elapsed = now.difference(timer.startTime!);
    final remaining = timer.duration - elapsed;

    if (remaining.inMilliseconds <= 0) {
      // Timer completed
      _completeTimer(timer);
    } else {
      // Update remaining time
      final updatedTimer = timer.copyWith(
        remainingTime: remaining,
      );
      activeTimer.value = updatedTimer;
      
      // Update in timers list
      final index = timers.indexWhere((t) => t.id == timer.id);
      if (index != -1) {
        timers[index] = updatedTimer;
      }
    }
  }

  Future<void> _loadTimers() async {
    try {
      final timersJson = _prefs.getStringList('timers') ?? [];
      final loadedTimers = timersJson
          .map((json) => TimerModel.fromJson(jsonDecode(json)))
          .toList();
      
      timers.assignAll(loadedTimers);
      
      // Find active timer
      final active = timers.firstWhereOrNull((timer) => timer.isRunning);
      if (active != null) {
        activeTimer.value = active;
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load timers: $e');
    }
  }

  Future<void> _saveTimers() async {
    try {
      final timersJson = timers
          .map((timer) => jsonEncode(timer.toJson()))
          .toList();
      await _prefs.setStringList('timers', timersJson);
    } catch (e) {
      Get.snackbar('Error', 'Failed to save timers: $e');
    }
  }

  Future<void> createTimer({
    required String title,
    required Duration duration,
  }) async {
    try {
      final timer = TimerModel(
        id: generateTimerId(),
        title: title,
        duration: duration,
      );
      
      timers.add(timer);
      await _saveTimers();
      Get.snackbar('Success', 'Timer created successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to create timer: $e');
    }
  }

  Future<void> startTimer(String timerId) async {
    try {
      final index = timers.indexWhere((timer) => timer.id == timerId);
      if (index == -1) return;

      // Stop any active timer first
      if (activeTimer.value != null) {
        await stopTimer(activeTimer.value!.id);
      }

      final timer = timers[index];
      final now = DateTime.now();
      final endTime = now.add(timer.remainingTime);
      
      final updatedTimer = timer.copyWith(
        isRunning: true,
        isPaused: false,
        startTime: now,
        endTime: endTime,
      );

      timers[index] = updatedTimer;
      activeTimer.value = updatedTimer;
      
      // Schedule notification
      await _notificationService.scheduleTimerNotification(
        id: int.parse(timerId),
        title: 'Timer Finished',
        body: '${timer.title} timer has finished',
        duration: timer.remainingTime,
      );
      
      await _saveTimers();
      Get.snackbar('Started', '${timer.title} timer started');
    } catch (e) {
      Get.snackbar('Error', 'Failed to start timer: $e');
    }
  }

  Future<void> pauseTimer(String timerId) async {
    try {
      final index = timers.indexWhere((timer) => timer.id == timerId);
      if (index == -1) return;

      final timer = timers[index];
      if (!timer.isRunning || timer.isPaused) return;

      final now = DateTime.now();
      final elapsed = timer.startTime != null 
          ? now.difference(timer.startTime!)
          : Duration.zero;
      final remaining = timer.duration - elapsed;

      final updatedTimer = timer.copyWith(
        isPaused: true,
        remainingTime: remaining,
        pauseTime: now,
      );

      timers[index] = updatedTimer;
      if (activeTimer.value?.id == timerId) {
        activeTimer.value = updatedTimer;
      }

      // Cancel notification
      await _notificationService.cancelNotification(int.parse(timerId));
      
      await _saveTimers();
      Get.snackbar('Paused', '${timer.title} timer paused');
    } catch (e) {
      Get.snackbar('Error', 'Failed to pause timer: $e');
    }
  }

  Future<void> resumeTimer(String timerId) async {
    try {
      final index = timers.indexWhere((timer) => timer.id == timerId);
      if (index == -1) return;

      final timer = timers[index];
      if (!timer.isRunning || !timer.isPaused) return;

      final now = DateTime.now();
      final endTime = now.add(timer.remainingTime);

      final updatedTimer = timer.copyWith(
        isPaused: false,
        startTime: now,
        endTime: endTime,
        pauseTime: null,
      );

      timers[index] = updatedTimer;
      if (activeTimer.value?.id == timerId) {
        activeTimer.value = updatedTimer;
      }

      // Reschedule notification
      await _notificationService.scheduleTimerNotification(
        id: int.parse(timerId),
        title: 'Timer Finished',
        body: '${timer.title} timer has finished',
        duration: timer.remainingTime,
      );
      
      await _saveTimers();
      Get.snackbar('Resumed', '${timer.title} timer resumed');
    } catch (e) {
      Get.snackbar('Error', 'Failed to resume timer: $e');
    }
  }

  Future<void> stopTimer(String timerId) async {
    try {
      final index = timers.indexWhere((timer) => timer.id == timerId);
      if (index == -1) return;

      final timer = timers[index];
      
      final updatedTimer = timer.copyWith(
        isRunning: false,
        isPaused: false,
        startTime: null,
        endTime: null,
        remainingTime: timer.duration, // Reset to original duration
      );

      timers[index] = updatedTimer;
      
      if (activeTimer.value?.id == timerId) {
        activeTimer.value = null;
      }

      // Cancel notification
      await _notificationService.cancelNotification(int.parse(timerId));
      
      await _saveTimers();
      Get.snackbar('Stopped', '${timer.title} timer stopped');
    } catch (e) {
      Get.snackbar('Error', 'Failed to stop timer: $e');
    }
  }

  Future<void> resetTimer(String timerId) async {
    try {
      final index = timers.indexWhere((timer) => timer.id == timerId);
      if (index == -1) return;

      final timer = timers[index];
      
      // Cancel notification if running
      if (timer.isRunning) {
        await _notificationService.cancelNotification(int.parse(timerId));
      }
      
      final updatedTimer = timer.copyWith(
        isRunning: false,
        isPaused: false,
        startTime: null,
        endTime: null,
        remainingTime: timer.duration,
      );

      timers[index] = updatedTimer;
      
      if (activeTimer.value?.id == timerId) {
        activeTimer.value = null;
      }
      
      await _saveTimers();
      Get.snackbar('Reset', '${timer.title} timer reset');
    } catch (e) {
      Get.snackbar('Error', 'Failed to reset timer: $e');
    }
  }

  Future<void> deleteTimer(String timerId) async {
    try {
      // Cancel notification if running
      await _notificationService.cancelNotification(int.parse(timerId));
      
      timers.removeWhere((timer) => timer.id == timerId);
      
      if (activeTimer.value?.id == timerId) {
        activeTimer.value = null;
      }
      
      await _saveTimers();
      Get.snackbar('Deleted', 'Timer deleted successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete timer: $e');
    }
  }

  Future<void> _completeTimer(TimerModel timer) async {
    try {
      // Play completion sound
      await _audioPlayer.play(AssetSource('sounds/timer_complete.mp3'));
      
      // Update timer state
      final updatedTimer = timer.copyWith(
        isRunning: false,
        isPaused: false,
        remainingTime: Duration.zero,
      );
      
      final index = timers.indexWhere((t) => t.id == timer.id);
      if (index != -1) {
        timers[index] = updatedTimer;
      }
      
      activeTimer.value = null;
      
      // Show completion dialog
      Get.dialog(
        TimerCompletedDialog(
          timer: timer,
          onRestart: () => _restartTimer(timer),
          onDismiss: () => Get.back(),
        ),
        barrierDismissible: false,
      );
      
      await _saveTimers();
    } catch (e) {
      Get.snackbar('Error', 'Failed to complete timer: $e');
    }
  }

  Future<void> _restartTimer(TimerModel timer) async {
    Get.back(); // Close dialog
    await resetTimer(timer.id);
    await startTimer(timer.id);
  }

  Future<void> addPresetTimer(Duration duration) async {
    final title = _formatDurationTitle(duration);
    await createTimer(title: title, duration: duration);
  }

  String _formatDurationTitle(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${hours}h ${minutes}m Timer';
    } else if (minutes > 0) {
      return '${minutes}m Timer';
    } else {
      return '${seconds}s Timer';
    }
  }

  List<TimerModel> get presetTimers => TimerModel.presetTimers;

  List<TimerModel> get customTimers => 
      timers.where((timer) => !presetTimers.any((preset) => preset.id == timer.id)).toList();

  List<TimerModel> get runningTimers => 
      timers.where((timer) => timer.isRunning).toList();

  bool get hasActiveTimer => activeTimer.value != null;

  String generateTimerId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}
