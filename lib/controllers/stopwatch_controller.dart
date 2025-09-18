import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/stopwatch_model.dart';

class StopwatchController extends GetxController {
  final Rx<StopwatchModel> stopwatch = StopwatchModel().obs;
  final RxBool isLoading = false.obs;
  late SharedPreferences _prefs;
  Timer? _stopwatchUpdateTimer;

  @override
  void onInit() {
    super.onInit();
    _initializeController();
  }

  @override
  void onClose() {
    _stopwatchUpdateTimer?.cancel();
    super.onClose();
  }

  Future<void> _initializeController() async {
    isLoading.value = true;
    try {
      _prefs = await SharedPreferences.getInstance();
      await _loadStopwatch();
      _startStopwatchUpdater();
    } catch (e) {
      Get.snackbar('Error', 'Failed to initialize stopwatch controller: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _startStopwatchUpdater() {
    _stopwatchUpdateTimer = Timer.periodic(const Duration(milliseconds: 10), (timer) {
      if (stopwatch.value.isActive) {
        _updateStopwatchTime();
      }
    });
  }

  void _updateStopwatchTime() {
    final current = stopwatch.value;
    if (!current.isRunning || current.isPaused || current.startTime == null) return;

    final now = DateTime.now();
    final elapsed = current.elapsedTime + now.difference(current.startTime!);
    
    stopwatch.value = current.copyWith(elapsedTime: elapsed);
  }

  Future<void> _loadStopwatch() async {
    try {
      final stopwatchJson = _prefs.getString('stopwatch');
      if (stopwatchJson != null) {
        final loadedStopwatch = StopwatchModel.fromJson(jsonDecode(stopwatchJson));
        
        // If stopwatch was running when app was closed, calculate elapsed time
        if (loadedStopwatch.isRunning && !loadedStopwatch.isPaused && loadedStopwatch.startTime != null) {
          final now = DateTime.now();
          final additionalElapsed = now.difference(loadedStopwatch.startTime!);
          final totalElapsed = loadedStopwatch.elapsedTime + additionalElapsed;
          
          stopwatch.value = loadedStopwatch.copyWith(
            elapsedTime: totalElapsed,
            startTime: now, // Reset start time to now for continued tracking
          );
        } else {
          stopwatch.value = loadedStopwatch;
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load stopwatch: $e');
    }
  }

  Future<void> _saveStopwatch() async {
    try {
      final stopwatchJson = jsonEncode(stopwatch.value.toJson());
      await _prefs.setString('stopwatch', stopwatchJson);
    } catch (e) {
      Get.snackbar('Error', 'Failed to save stopwatch: $e');
    }
  }

  Future<void> startStopwatch() async {
    try {
      final current = stopwatch.value;
      final now = DateTime.now();
      
      if (current.isPaused) {
        // Resume from pause
        stopwatch.value = current.copyWith(
          isRunning: true,
          isPaused: false,
          startTime: now,
          pauseTime: null,
        );
      } else {
        // Start fresh or continue
        stopwatch.value = current.copyWith(
          isRunning: true,
          isPaused: false,
          startTime: now,
        );
      }
      
      await _saveStopwatch();
    } catch (e) {
      Get.snackbar('Error', 'Failed to start stopwatch: $e');
    }
  }

  Future<void> pauseStopwatch() async {
    try {
      final current = stopwatch.value;
      if (!current.isRunning || current.isPaused) return;

      final now = DateTime.now();
      final elapsed = current.startTime != null 
          ? current.elapsedTime + now.difference(current.startTime!)
          : current.elapsedTime;

      stopwatch.value = current.copyWith(
        isPaused: true,
        elapsedTime: elapsed,
        pauseTime: now,
      );
      
      await _saveStopwatch();
    } catch (e) {
      Get.snackbar('Error', 'Failed to pause stopwatch: $e');
    }
  }

  Future<void> stopStopwatch() async {
    try {
      final current = stopwatch.value;
      
      // Calculate final elapsed time if running
      Duration finalElapsed = current.elapsedTime;
      if (current.isRunning && !current.isPaused && current.startTime != null) {
        final now = DateTime.now();
        finalElapsed = current.elapsedTime + now.difference(current.startTime!);
      }

      stopwatch.value = current.copyWith(
        isRunning: false,
        isPaused: false,
        elapsedTime: finalElapsed,
        startTime: null,
        pauseTime: null,
      );
      
      await _saveStopwatch();
    } catch (e) {
      Get.snackbar('Error', 'Failed to stop stopwatch: $e');
    }
  }

  Future<void> resetStopwatch() async {
    try {
      stopwatch.value = StopwatchModel();
      await _saveStopwatch();
    } catch (e) {
      Get.snackbar('Error', 'Failed to reset stopwatch: $e');
    }
  }

  Future<void> addLap() async {
    try {
      final current = stopwatch.value;
      if (!current.canLap) return;

      // Calculate current elapsed time
      Duration currentElapsed = current.elapsedTime;
      if (current.startTime != null) {
        final now = DateTime.now();
        currentElapsed = current.elapsedTime + now.difference(current.startTime!);
      }

      // Calculate lap time
      Duration lapTime;
      if (current.laps.isEmpty) {
        lapTime = currentElapsed;
      } else {
        lapTime = currentElapsed - current.laps.last.totalTime;
      }

      // Create new lap
      final newLap = StopwatchLap(
        lapNumber: current.laps.length + 1,
        lapTime: lapTime,
        totalTime: currentElapsed,
      );

      // Update stopwatch with new lap
      final updatedLaps = List<StopwatchLap>.from(current.laps)..add(newLap);
      
      stopwatch.value = current.copyWith(
        laps: updatedLaps,
        elapsedTime: currentElapsed,
      );
      
      await _saveStopwatch();
    } catch (e) {
      Get.snackbar('Error', 'Failed to add lap: $e');
    }
  }

  Future<void> clearLaps() async {
    try {
      final current = stopwatch.value;
      stopwatch.value = current.copyWith(laps: []);
      await _saveStopwatch();
    } catch (e) {
      Get.snackbar('Error', 'Failed to clear laps: $e');
    }
  }

  String get formattedTime {
    final current = stopwatch.value;
    Duration displayTime = current.elapsedTime;
    
    // If running and not paused, add current session time
    if (current.isRunning && !current.isPaused && current.startTime != null) {
      final now = DateTime.now();
      displayTime = current.elapsedTime + now.difference(current.startTime!);
    }
    
    final minutes = displayTime.inMinutes;
    final seconds = displayTime.inSeconds.remainder(60);
    final milliseconds = displayTime.inMilliseconds.remainder(1000);
    
    return '${minutes.toString().padLeft(2, '0')}:'
           '${seconds.toString().padLeft(2, '0')}.'
           '${(milliseconds ~/ 10).toString().padLeft(2, '0')}';
  }

  bool get isRunning => stopwatch.value.isRunning;
  bool get isPaused => stopwatch.value.isPaused;
  bool get isActive => stopwatch.value.isActive;
  bool get canLap => stopwatch.value.canLap;
  bool get hasLaps => stopwatch.value.hasLaps;
  
  List<StopwatchLap> get laps => stopwatch.value.laps.reversed.toList(); // Show newest first
  StopwatchLap? get fastestLap => stopwatch.value.fastestLap;
  StopwatchLap? get slowestLap => stopwatch.value.slowestLap;
  Duration get averageLapTime => stopwatch.value.averageLapTime;

  String get lapStatistics {
    if (!hasLaps) return '';
    
    final fastest = fastestLap;
    final slowest = slowestLap;
    final average = averageLapTime;
    
    final fastestTime = fastest?.formattedLapTime ?? '--:--';
    final slowestTime = slowest?.formattedLapTime ?? '--:--';
    final averageTime = '${average.inMinutes.toString().padLeft(2, '0')}:'
                       '${average.inSeconds.remainder(60).toString().padLeft(2, '0')}.'
                       '${(average.inMilliseconds.remainder(1000) ~/ 10).toString().padLeft(2, '0')}';
    
    return 'Fastest: $fastestTime • Slowest: $slowestTime • Average: $averageTime';
  }

  // Get lap performance indicator (faster/slower than average)
  String getLapPerformance(StopwatchLap lap) {
    if (laps.length < 2) return '';
    
    final avgTime = averageLapTime.inMilliseconds;
    final lapTime = lap.lapTime.inMilliseconds;
    
    if (lapTime < avgTime) {
      final diff = avgTime - lapTime;
      final diffSeconds = (diff / 1000).toStringAsFixed(2);
      return '-${diffSeconds}s';
    } else if (lapTime > avgTime) {
      final diff = lapTime - avgTime;
      final diffSeconds = (diff / 1000).toStringAsFixed(2);
      return '+${diffSeconds}s';
    }
    
    return '±0.00s';
  }

  // Get lap color based on performance
  Color getLapColor(StopwatchLap lap) {
    if (laps.length < 2) return Get.theme.colorScheme.onSurface;
    
    final fastest = fastestLap;
    final slowest = slowestLap;
    
    if (fastest != null && lap.lapNumber == fastest.lapNumber) {
      return Get.theme.colorScheme.primary; // Green for fastest
    } else if (slowest != null && lap.lapNumber == slowest.lapNumber) {
      return Get.theme.colorScheme.error; // Red for slowest
    }
    
    return Get.theme.colorScheme.onSurface; // Default color
  }
}
