import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/world_clock_model.dart';

class WorldClockController extends GetxController {
  final RxList<WorldClockModel> worldClocks = <WorldClockModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString currentTime = ''.obs;
  late SharedPreferences _prefs;
  Timer? _timeUpdateTimer;

  @override
  void onInit() {
    super.onInit();
    _initializeController();
    _startTimeUpdater();
  }

  @override
  void onClose() {
    _timeUpdateTimer?.cancel();
    super.onClose();
  }

  Future<void> _initializeController() async {
    isLoading.value = true;
    try {
      _prefs = await SharedPreferences.getInstance();
      await _loadWorldClocks();
      _updateCurrentTime();
    } catch (e) {
      Get.snackbar('Error', 'Failed to initialize world clock: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _startTimeUpdater() {
    _timeUpdateTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateCurrentTime();
      worldClocks.refresh(); // Trigger UI update for all clocks
    });
  }

  void _updateCurrentTime() {
    final now = DateTime.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    final second = now.second.toString().padLeft(2, '0');
    currentTime.value = '$hour:$minute:$second';
  }

  Future<void> _loadWorldClocks() async {
    try {
      final clocksJson = _prefs.getStringList('world_clocks') ?? [];
      final loadedClocks = clocksJson
          .map((json) => WorldClockModel.fromJson(jsonDecode(json)))
          .toList();
      
      // Add default clocks if none exist
      if (loadedClocks.isEmpty) {
        loadedClocks.addAll(_getDefaultWorldClocks());
        await _saveWorldClocks();
      }
      
      worldClocks.assignAll(loadedClocks);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load world clocks: $e');
    }
  }

  Future<void> _saveWorldClocks() async {
    try {
      final clocksJson = worldClocks
          .map((clock) => jsonEncode(clock.toJson()))
          .toList();
      await _prefs.setStringList('world_clocks', clocksJson);
    } catch (e) {
      Get.snackbar('Error', 'Failed to save world clocks: $e');
    }
  }

  List<WorldClockModel> _getDefaultWorldClocks() {
    return [
      WorldClockModel(
        id: 'local',
        cityName: 'Local',
        countryName: 'Current Location',
        timezone: DateTime.now().timeZoneName,
        latitude: 0.0,
        longitude: 0.0,
        utcOffset: DateTime.now().timeZoneOffset.inSeconds,
      ),
      WorldClockModel(
        id: 'london',
        cityName: 'London',
        countryName: 'United Kingdom',
        timezone: 'Europe/London',
        latitude: 51.5074,
        longitude: -0.1278,
        utcOffset: 0, // UTC
      ),
      WorldClockModel(
        id: 'new_york',
        cityName: 'New York',
        countryName: 'United States',
        timezone: 'America/New_York',
        latitude: 40.7128,
        longitude: -74.0060,
        utcOffset: -18000, // UTC-5
      ),
      WorldClockModel(
        id: 'tokyo',
        cityName: 'Tokyo',
        countryName: 'Japan',
        timezone: 'Asia/Tokyo',
        latitude: 35.6762,
        longitude: 139.6503,
        utcOffset: 32400, // UTC+9
      ),
      WorldClockModel(
        id: 'sydney',
        cityName: 'Sydney',
        countryName: 'Australia',
        timezone: 'Australia/Sydney',
        latitude: -33.8688,
        longitude: 151.2093,
        utcOffset: 36000, // UTC+10
      ),
    ];
  }

  Future<void> addWorldClock(WorldClockModel clock) async {
    try {
      worldClocks.add(clock);
      await _saveWorldClocks();
      Get.snackbar('Success', 'World clock added successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to add world clock: $e');
    }
  }

  Future<void> removeWorldClock(String clockId) async {
    try {
      worldClocks.removeWhere((clock) => clock.id == clockId);
      await _saveWorldClocks();
      Get.snackbar('Success', 'World clock removed successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to remove world clock: $e');
    }
  }

  Future<void> reorderWorldClocks(int oldIndex, int newIndex) async {
    try {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final clock = worldClocks.removeAt(oldIndex);
      worldClocks.insert(newIndex, clock);
      await _saveWorldClocks();
    } catch (e) {
      Get.snackbar('Error', 'Failed to reorder world clocks: $e');
    }
  }

  Future<List<WorldClockModel>> searchCities(String query) async {
    if (query.length < 2) return [];

    try {
      isLoading.value = true;
      
      // Using a free timezone API to search for cities
      final response = await http.get(
        Uri.parse('http://worldtimeapi.org/api/timezone'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> timezones = jsonDecode(response.body);
        
        final searchResults = <WorldClockModel>[];
        
        for (final timezone in timezones) {
          final parts = timezone.toString().split('/');
          if (parts.length >= 2) {
            final city = parts.last.replaceAll('_', ' ');
            final region = parts.first;
            
            if (city.toLowerCase().contains(query.toLowerCase()) ||
                region.toLowerCase().contains(query.toLowerCase())) {
              
              // Get timezone info
              final timezoneResponse = await http.get(
                Uri.parse('http://worldtimeapi.org/api/timezone/$timezone'),
              );
              
              if (timezoneResponse.statusCode == 200) {
                final timezoneData = jsonDecode(timezoneResponse.body);
                
                searchResults.add(WorldClockModel(
                  id: timezone.toString().toLowerCase().replaceAll('/', '_'),
                  cityName: city,
                  countryName: region.replaceAll('_', ' '),
                  timezone: timezone.toString(),
                  latitude: 0.0, // Would need geocoding API for exact coordinates
                  longitude: 0.0,
                  utcOffset: _parseUtcOffset(timezoneData['utc_offset']),
                ));
              }
              
              // Limit results to prevent too many API calls
              if (searchResults.length >= 10) break;
            }
          }
        }
        
        return searchResults;
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to search cities: $e');
    } finally {
      isLoading.value = false;
    }
    
    return [];
  }

  int _parseUtcOffset(String utcOffsetString) {
    // Parse UTC offset string like "+09:00" or "-05:00"
    try {
      final sign = utcOffsetString.startsWith('-') ? -1 : 1;
      final parts = utcOffsetString.substring(1).split(':');
      final hours = int.parse(parts[0]);
      final minutes = int.parse(parts[1]);
      return sign * (hours * 3600 + minutes * 60);
    } catch (e) {
      return 0; // Default to UTC if parsing fails
    }
  }

  Future<void> refreshWorldClocks() async {
    try {
      isLoading.value = true;
      
      // Update UTC offsets for all clocks by fetching current timezone data
      for (int i = 0; i < worldClocks.length; i++) {
        final clock = worldClocks[i];
        if (clock.id == 'local') continue; // Skip local time
        
        try {
          final response = await http.get(
            Uri.parse('http://worldtimeapi.org/api/timezone/${clock.timezone}'),
          );
          
          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            final updatedClock = clock.copyWith(
              utcOffset: _parseUtcOffset(data['utc_offset']),
            );
            worldClocks[i] = updatedClock;
          }
        } catch (e) {
          print('Failed to update clock ${clock.cityName}: $e');
        }
      }
      
      await _saveWorldClocks();
      Get.snackbar('Success', 'World clocks refreshed');
    } catch (e) {
      Get.snackbar('Error', 'Failed to refresh world clocks: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String get localTimeFormatted {
    final now = DateTime.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String get localDateFormatted {
    final now = DateTime.now();
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    const weekdays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 
      'Friday', 'Saturday', 'Sunday'
    ];
    
    return '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }

  List<WorldClockModel> get sortedWorldClocks {
    final sorted = List<WorldClockModel>.from(worldClocks);
    sorted.sort((a, b) {
      // Local time always first
      if (a.id == 'local') return -1;
      if (b.id == 'local') return 1;
      
      // Then sort by UTC offset
      return a.utcOffset.compareTo(b.utcOffset);
    });
    return sorted;
  }

  String generateClockId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}
