class WorldClockModel {
  final String id;
  final String cityName;
  final String countryName;
  final String timezone;
  final double latitude;
  final double longitude;
  final int utcOffset; // in seconds

  WorldClockModel({
    required this.id,
    required this.cityName,
    required this.countryName,
    required this.timezone,
    required this.latitude,
    required this.longitude,
    required this.utcOffset,
  });

  WorldClockModel copyWith({
    String? id,
    String? cityName,
    String? countryName,
    String? timezone,
    double? latitude,
    double? longitude,
    int? utcOffset,
  }) {
    return WorldClockModel(
      id: id ?? this.id,
      cityName: cityName ?? this.cityName,
      countryName: countryName ?? this.countryName,
      timezone: timezone ?? this.timezone,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      utcOffset: utcOffset ?? this.utcOffset,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cityName': cityName,
      'countryName': countryName,
      'timezone': timezone,
      'latitude': latitude,
      'longitude': longitude,
      'utcOffset': utcOffset,
    };
  }

  factory WorldClockModel.fromJson(Map<String, dynamic> json) {
    return WorldClockModel(
      id: json['id'],
      cityName: json['cityName'],
      countryName: json['countryName'],
      timezone: json['timezone'],
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      utcOffset: json['utcOffset'],
    );
  }

  DateTime get currentTime {
    final now = DateTime.now().toUtc();
    return now.add(Duration(seconds: utcOffset));
  }

  String get formattedTime {
    final time = currentTime;
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String get formattedDate {
    final time = currentTime;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[time.month - 1]} ${time.day}';
  }

  String get displayName => '$cityName, $countryName';

  int get timeDifferenceFromLocal {
    final localOffset = DateTime.now().timeZoneOffset.inSeconds;
    return utcOffset - localOffset;
  }

  String get timeDifferenceText {
    final diff = timeDifferenceFromLocal;
    if (diff == 0) return 'Same time';
    
    final hours = (diff.abs() / 3600).floor();
    final minutes = ((diff.abs() % 3600) / 60).floor();
    
    String result = '';
    if (hours > 0) result += '${hours}h ';
    if (minutes > 0) result += '${minutes}m ';
    
    return '${diff > 0 ? '+' : '-'}$result';
  }
}
