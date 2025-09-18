class AlarmModel {
  final String id;
  final String title;
  final DateTime time;
  final bool isEnabled;
  final List<int> repeatDays; // 1-7 for Monday-Sunday
  final int snoozeMinutes;
  final String soundPath;
  final bool vibrate;

  AlarmModel({
    required this.id,
    required this.title,
    required this.time,
    this.isEnabled = true,
    this.repeatDays = const [],
    this.snoozeMinutes = 5,
    this.soundPath = 'assets/sounds/default_alarm.mp3',
    this.vibrate = true,
  });

  AlarmModel copyWith({
    String? id,
    String? title,
    DateTime? time,
    bool? isEnabled,
    List<int>? repeatDays,
    int? snoozeMinutes,
    String? soundPath,
    bool? vibrate,
  }) {
    return AlarmModel(
      id: id ?? this.id,
      title: title ?? this.title,
      time: time ?? this.time,
      isEnabled: isEnabled ?? this.isEnabled,
      repeatDays: repeatDays ?? this.repeatDays,
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
      soundPath: soundPath ?? this.soundPath,
      vibrate: vibrate ?? this.vibrate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'time': time.millisecondsSinceEpoch,
      'isEnabled': isEnabled,
      'repeatDays': repeatDays,
      'snoozeMinutes': snoozeMinutes,
      'soundPath': soundPath,
      'vibrate': vibrate,
    };
  }

  factory AlarmModel.fromJson(Map<String, dynamic> json) {
    return AlarmModel(
      id: json['id'],
      title: json['title'],
      time: DateTime.fromMillisecondsSinceEpoch(json['time']),
      isEnabled: json['isEnabled'] ?? true,
      repeatDays: List<int>.from(json['repeatDays'] ?? []),
      snoozeMinutes: json['snoozeMinutes'] ?? 5,
      soundPath: json['soundPath'] ?? 'assets/sounds/default_alarm.mp3',
      vibrate: json['vibrate'] ?? true,
    );
  }

  String get formattedTime {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String get repeatText {
    if (repeatDays.isEmpty) return 'Once';
    if (repeatDays.length == 7) return 'Every day';
    if (repeatDays.length == 5 && 
        repeatDays.every((day) => day >= 1 && day <= 5)) {
      return 'Weekdays';
    }
    if (repeatDays.length == 2 && 
        repeatDays.contains(6) && repeatDays.contains(7)) {
      return 'Weekends';
    }
    
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return repeatDays.map((day) => dayNames[day - 1]).join(', ');
  }
}
