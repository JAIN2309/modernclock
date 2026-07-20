# modernclock

[![Live Demo](https://img.shields.io/badge/demo-live-blue.svg)](https://jain2309.github.io/modernclock/)

A new Flutter project.

## Getting Started

# Modern Clock App

A comprehensive alarm clock application built with Flutter and GetX, featuring alarms, world clock, stopwatch, and timer functionality with background processing capabilities.

## Features

### 🚨 Alarm System
- **Custom Alarms**: Set alarms with custom titles and times
- **Repeat Options**: Daily, weekdays, weekends, or custom days
- **Multiple Alarm Sounds**: Choose from various built-in alarm tones
- **Snooze Functionality**: Customizable snooze duration (1-30 minutes)
- **Background Processing**: Alarms work even when app is closed
- **Full-Screen Overlay**: Beautiful alarm screen with dismiss/snooze options

### 🌍 World Clock
- **Multiple Timezones**: Track time across different cities
- **Real-time Updates**: Live time display with second precision
- **Search Cities**: Find and add cities from around the world
- **Time Difference**: Shows offset from local time
- **Reorderable List**: Drag to reorder your clocks

### ⏱️ Stopwatch
- **High Precision**: 10ms accuracy timing
- **Lap Functionality**: Record and track lap times
- **Performance Analytics**: Shows fastest, slowest, and average laps
- **Color-coded Results**: Visual indicators for lap performance

### ⏲️ Timer
- **Preset Timers**: Quick access to 2, 5, 10, 15, 30, 60-minute timers
- **Custom Timers**: Create timers with any duration
- **Progress Tracking**: Visual progress bar and remaining time
- **Background Notifications**: Timer alerts even when app is minimized

### 🎨 Modern UI
- **Material 3 Design**: Latest Material Design guidelines
- **Dark/Light Theme**: Automatic theme switching
- **Responsive Layout**: Optimized for different screen sizes
- **Smooth Animations**: Polished user experience

## Setup Instructions

### Prerequisites
- Flutter SDK (3.6.1 or higher)
- Android Studio / VS Code
- Android device or emulator for testing

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd modernclock
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Add Alarm Sound Files**
   Replace the placeholder files in `assets/sounds/` with actual MP3 audio files:
   - `default_alarm.mp3` - Default alarm sound
   - `gentle_chime.mp3` - Gentle wake-up sound
   - `classic_bell.mp3` - Traditional bell sound
   - `digital_beep.mp3` - Modern digital sound
   - `timer_complete.mp3` - Timer completion sound

4. **Configure Permissions (Android)**
   The app requires several permissions for full functionality:
   - Exact alarms (Android 12+)
   - Notifications
   - System alert window (for alarm overlay)
   - Wake lock
   - Vibration
   - Boot completed (to restart alarms after reboot)

5. **Run the app**
   ```bash
   flutter run
   ```

### Background Functionality Setup

#### Android
1. **Disable Battery Optimization**
   - Go to Settings > Apps > Modern Clock > Battery
   - Select "Don't optimize" or "Allow background activity"

2. **Allow System Alert Window**
   - The app will request permission to display over other apps
   - This is required for the full-screen alarm overlay

3. **Notification Permissions**
   - Grant notification permissions when prompted
   - Ensure notifications are not blocked in system settings

#### iOS
1. **Background App Refresh**
   - Enable Background App Refresh for the app in iOS Settings

2. **Notification Permissions**
   - Allow notifications when prompted

## Technical Architecture

### State Management
- **GetX**: Reactive state management with Obx
- **Controllers**: Separate controllers for each feature (Alarm, WorldClock, Timer, Stopwatch)
- **Persistent Storage**: SharedPreferences for data persistence

### Background Processing
- **WorkManager**: Handles background alarm checking
- **Local Notifications**: System notifications for alarms and timers
- **Isolate Communication**: Background-to-foreground communication

### Audio System
- **AudioPlayers**: Alarm sound playback
- **Multiple Sound Support**: Selectable alarm tones
- **Sound Preview**: Test sounds before selection

### Models
- **AlarmModel**: Complete alarm data with serialization
- **WorldClockModel**: Timezone and city information
- **TimerModel**: Timer state and progress tracking
- **StopwatchModel**: Stopwatch and lap data

## Dependencies

```yaml
dependencies:
  get: ^4.6.6                              # State management
  timezone: ^0.9.2                         # Timezone handling
  flutter_local_notifications: ^17.2.2     # Local notifications
  audioplayers: ^6.0.0                     # Audio playback
  http: ^1.1.0                            # HTTP requests
  shared_preferences: ^2.2.2               # Data persistence
  permission_handler: ^11.3.1              # Permission handling
  workmanager: ^0.5.2                      # Background processing
  wakelock_plus: ^1.2.1                    # Wake lock
  system_alert_window: ^2.0.2              # System overlay
```

## Troubleshooting

### Alarms Not Working in Background
1. Check battery optimization settings
2. Ensure notification permissions are granted
3. Verify exact alarm permission (Android 12+)
4. Check if background app refresh is enabled (iOS)

### Sound Not Playing
1. Ensure audio files are properly placed in `assets/sounds/`
2. Check device volume settings
3. Verify audio files are valid MP3 format

### Notifications Not Showing
1. Check notification permissions
2. Verify notification channels are not blocked
3. Ensure Do Not Disturb is not blocking alarms

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions, please open an issue in the repository.
