import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../models/alarm_model.dart';
import '../services/alarm_sound_service.dart';
import '../controllers/alarm_controller.dart';

class AlarmOverlayScreen extends StatefulWidget {
  final AlarmModel alarm;

  const AlarmOverlayScreen({
    super.key,
    required this.alarm,
  });

  @override
  State<AlarmOverlayScreen> createState() => _AlarmOverlayScreenState();
}

class _AlarmOverlayScreenState extends State<AlarmOverlayScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _slideController;
  late Animation<double> _pulseAnimation;
  late Animation<Offset> _slideAnimation;
  
  final AlarmSoundService _soundService = AlarmSoundService();
  bool _isDismissing = false;

  @override
  void initState() {
    super.initState();
    
    // Keep screen awake
    WakelockPlus.enable();
    
    // Initialize animations
    _pulseController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutBack,
    ));
    
    // Start animations
    _pulseController.repeat(reverse: true);
    _slideController.forward();
    
    // Play alarm sound
    _soundService.playAlarmSound(widget.alarm.soundPath);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _slideController.dispose();
    _soundService.stopAlarmSound();
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.orange.shade900,
              Colors.red.shade900,
              Colors.black,
            ],
          ),
        ),
        child: SafeArea(
          child: SlideTransition(
            position: _slideAnimation,
            child: Column(
              children: [
                Expanded(
                  flex: 2,
                  child: _buildTimeDisplay(),
                ),
                Expanded(
                  flex: 3,
                  child: _buildAlarmInfo(),
                ),
                Expanded(
                  flex: 2,
                  child: _buildActionButtons(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeDisplay() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'ALARM',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white70,
              letterSpacing: 4,
              fontWeight: FontWeight.w300,
            ),
          ),
          const SizedBox(height: 16),
          StreamBuilder(
            stream: Stream.periodic(const Duration(seconds: 1)),
            builder: (context, snapshot) {
              final now = DateTime.now();
              final timeString = '${now.hour.toString().padLeft(2, '0')}:'
                                '${now.minute.toString().padLeft(2, '0')}';
              return Text(
                timeString,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: Colors.white,
                  fontSize: 72,
                  fontWeight: FontWeight.w200,
                ),
              );
            },
          ),
          Text(
            _formatDate(DateTime.now()),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlarmInfo() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _pulseAnimation.value,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.alarm,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 32),
          Text(
            widget.alarm.title,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Scheduled for ${widget.alarm.formattedTime}',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.white70,
            ),
          ),
          if (widget.alarm.repeatDays.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              widget.alarm.repeatText,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white60,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.snooze,
                  label: 'Snooze\n${widget.alarm.snoozeMinutes}m',
                  onPressed: _isDismissing ? null : _snoozeAlarm,
                  backgroundColor: Colors.orange.shade700,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.alarm_off,
                  label: 'Dismiss',
                  onPressed: _isDismissing ? null : _dismissAlarm,
                  backgroundColor: Colors.green.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: _isDismissing ? null : _pauseAlarm,
            child: Text(
              'Pause for 1 minute',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    required Color backgroundColor,
  }) {
    return SizedBox(
      height: 80,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _snoozeAlarm() {
    if (_isDismissing) return;
    
    setState(() {
      _isDismissing = true;
    });

    _soundService.stopAlarmSound();
    
    // Schedule snooze through controller
    final controller = Get.find<AlarmController>();
    controller.snoozeAlarm(widget.alarm);
    
    _closeAlarm();
  }

  void _dismissAlarm() {
    if (_isDismissing) return;
    
    setState(() {
      _isDismissing = true;
    });

    _soundService.stopAlarmSound();
    
    // Dismiss alarm through controller
    final controller = Get.find<AlarmController>();
    controller.dismissAlarm(widget.alarm);
    
    _closeAlarm();
  }

  void _pauseAlarm() {
    if (_isDismissing) return;
    
    _soundService.stopAlarmSound();
    
    // Schedule alarm to ring again in 1 minute
    Future.delayed(const Duration(minutes: 1), () {
      if (mounted && !_isDismissing) {
        _soundService.playAlarmSound(widget.alarm.soundPath);
      }
    });
  }

  void _closeAlarm() {
    _slideController.reverse().then((_) {
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  String _formatDate(DateTime date) {
    const weekdays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday',
      'Friday', 'Saturday', 'Sunday'
    ];
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    
    return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }
}
