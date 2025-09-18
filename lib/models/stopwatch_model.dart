class StopwatchLap {
  final int lapNumber;
  final Duration lapTime;
  final Duration totalTime;

  StopwatchLap({
    required this.lapNumber,
    required this.lapTime,
    required this.totalTime,
  });

  Map<String, dynamic> toJson() {
    return {
      'lapNumber': lapNumber,
      'lapTime': lapTime.inMilliseconds,
      'totalTime': totalTime.inMilliseconds,
    };
  }

  factory StopwatchLap.fromJson(Map<String, dynamic> json) {
    return StopwatchLap(
      lapNumber: json['lapNumber'],
      lapTime: Duration(milliseconds: json['lapTime']),
      totalTime: Duration(milliseconds: json['totalTime']),
    );
  }

  String get formattedLapTime {
    final minutes = lapTime.inMinutes;
    final seconds = lapTime.inSeconds.remainder(60);
    final milliseconds = lapTime.inMilliseconds.remainder(1000);
    
    return '${minutes.toString().padLeft(2, '0')}:'
           '${seconds.toString().padLeft(2, '0')}.'
           '${(milliseconds ~/ 10).toString().padLeft(2, '0')}';
  }

  String get formattedTotalTime {
    final minutes = totalTime.inMinutes;
    final seconds = totalTime.inSeconds.remainder(60);
    final milliseconds = totalTime.inMilliseconds.remainder(1000);
    
    return '${minutes.toString().padLeft(2, '0')}:'
           '${seconds.toString().padLeft(2, '0')}.'
           '${(milliseconds ~/ 10).toString().padLeft(2, '0')}';
  }
}

class StopwatchModel {
  final Duration elapsedTime;
  final bool isRunning;
  final bool isPaused;
  final DateTime? startTime;
  final DateTime? pauseTime;
  final List<StopwatchLap> laps;

  StopwatchModel({
    this.elapsedTime = Duration.zero,
    this.isRunning = false,
    this.isPaused = false,
    this.startTime,
    this.pauseTime,
    this.laps = const [],
  });

  StopwatchModel copyWith({
    Duration? elapsedTime,
    bool? isRunning,
    bool? isPaused,
    DateTime? startTime,
    DateTime? pauseTime,
    List<StopwatchLap>? laps,
  }) {
    return StopwatchModel(
      elapsedTime: elapsedTime ?? this.elapsedTime,
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
      startTime: startTime ?? this.startTime,
      pauseTime: pauseTime ?? this.pauseTime,
      laps: laps ?? this.laps,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'elapsedTime': elapsedTime.inMilliseconds,
      'isRunning': isRunning,
      'isPaused': isPaused,
      'startTime': startTime?.millisecondsSinceEpoch,
      'pauseTime': pauseTime?.millisecondsSinceEpoch,
      'laps': laps.map((lap) => lap.toJson()).toList(),
    };
  }

  factory StopwatchModel.fromJson(Map<String, dynamic> json) {
    return StopwatchModel(
      elapsedTime: Duration(milliseconds: json['elapsedTime']),
      isRunning: json['isRunning'] ?? false,
      isPaused: json['isPaused'] ?? false,
      startTime: json['startTime'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(json['startTime'])
          : null,
      pauseTime: json['pauseTime'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(json['pauseTime'])
          : null,
      laps: (json['laps'] as List<dynamic>?)
          ?.map((lap) => StopwatchLap.fromJson(lap))
          .toList() ?? [],
    );
  }

  String get formattedTime {
    final minutes = elapsedTime.inMinutes;
    final seconds = elapsedTime.inSeconds.remainder(60);
    final milliseconds = elapsedTime.inMilliseconds.remainder(1000);
    
    return '${minutes.toString().padLeft(2, '0')}:'
           '${seconds.toString().padLeft(2, '0')}.'
           '${(milliseconds ~/ 10).toString().padLeft(2, '0')}';
  }

  Duration get currentElapsedTime {
    if (!isRunning) return elapsedTime;
    
    final now = DateTime.now();
    if (startTime == null) return elapsedTime;
    
    if (isPaused && pauseTime != null) {
      return elapsedTime;
    }
    
    return elapsedTime + now.difference(startTime!);
  }

  bool get isActive => isRunning && !isPaused;

  bool get canLap => isRunning;

  bool get hasLaps => laps.isNotEmpty;

  StopwatchLap? get fastestLap {
    if (laps.isEmpty) return null;
    return laps.reduce((a, b) => 
        a.lapTime.inMilliseconds < b.lapTime.inMilliseconds ? a : b);
  }

  StopwatchLap? get slowestLap {
    if (laps.isEmpty) return null;
    return laps.reduce((a, b) => 
        a.lapTime.inMilliseconds > b.lapTime.inMilliseconds ? a : b);
  }

  Duration get averageLapTime {
    if (laps.isEmpty) return Duration.zero;
    final totalLapTime = laps.fold<Duration>(
      Duration.zero,
      (sum, lap) => sum + lap.lapTime,
    );
    return Duration(
      milliseconds: totalLapTime.inMilliseconds ~/ laps.length,
    );
  }
}
