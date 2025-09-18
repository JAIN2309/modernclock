class TimerModel {
  final String id;
  final String title;
  final Duration duration;
  final Duration remainingTime;
  final bool isRunning;
  final bool isPaused;
  final DateTime? startTime;
  final DateTime? endTime;
  final DateTime? pauseTime;

  TimerModel({
    required this.id,
    required this.title,
    required this.duration,
    Duration? remainingTime,
    this.isRunning = false,
    this.isPaused = false,
    this.startTime,
    this.endTime,
    this.pauseTime,
  }) : remainingTime = remainingTime ?? duration;

  TimerModel copyWith({
    String? id,
    String? title,
    Duration? duration,
    Duration? remainingTime,
    bool? isRunning,
    bool? isPaused,
    DateTime? startTime,
    DateTime? endTime,
    DateTime? pauseTime,
  }) {
    return TimerModel(
      id: id ?? this.id,
      title: title ?? this.title,
      duration: duration ?? this.duration,
      remainingTime: remainingTime ?? this.remainingTime,
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      pauseTime: pauseTime ?? this.pauseTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'duration': duration.inMilliseconds,
      'remainingTime': remainingTime.inMilliseconds,
      'isRunning': isRunning,
      'isPaused': isPaused,
      'startTime': startTime?.millisecondsSinceEpoch,
      'endTime': endTime?.millisecondsSinceEpoch,
      'pauseTime': pauseTime?.millisecondsSinceEpoch,
    };
  }

  factory TimerModel.fromJson(Map<String, dynamic> json) {
    return TimerModel(
      id: json['id'],
      title: json['title'],
      duration: Duration(milliseconds: json['duration']),
      remainingTime: Duration(milliseconds: json['remainingTime']),
      isRunning: json['isRunning'] ?? false,
      isPaused: json['isPaused'] ?? false,
      startTime: json['startTime'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(json['startTime'])
          : null,
      endTime: json['endTime'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(json['endTime'])
          : null,
      pauseTime: json['pauseTime'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(json['pauseTime'])
          : null,
    );
  }

  String get formattedTime {
    final hours = remainingTime.inHours;
    final minutes = remainingTime.inMinutes.remainder(60);
    final seconds = remainingTime.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
             '${minutes.toString().padLeft(2, '0')}:'
             '${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:'
             '${seconds.toString().padLeft(2, '0')}';
    }
  }

  String get formattedDuration {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  double get progress {
    if (duration.inMilliseconds == 0) return 0.0;
    return 1.0 - (remainingTime.inMilliseconds / duration.inMilliseconds);
  }

  bool get isCompleted => remainingTime.inMilliseconds <= 0;

  bool get isActive => isRunning && !isPaused;

  // Preset timer durations
  static List<TimerModel> get presetTimers => [
    TimerModel(
      id: 'preset_2',
      title: '2 Minutes',
      duration: const Duration(minutes: 2),
    ),
    TimerModel(
      id: 'preset_5',
      title: '5 Minutes',
      duration: const Duration(minutes: 5),
    ),
    TimerModel(
      id: 'preset_10',
      title: '10 Minutes',
      duration: const Duration(minutes: 10),
    ),
    TimerModel(
      id: 'preset_15',
      title: '15 Minutes',
      duration: const Duration(minutes: 15),
    ),
    TimerModel(
      id: 'preset_30',
      title: '30 Minutes',
      duration: const Duration(minutes: 30),
    ),
    TimerModel(
      id: 'preset_60',
      title: '1 Hour',
      duration: const Duration(minutes: 60),
    ),
  ];
}
