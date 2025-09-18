import 'package:flutter/material.dart';
import '../models/timer_model.dart';

class TimerCompletedDialog extends StatelessWidget {
  final TimerModel timer;
  final VoidCallback onRestart;
  final VoidCallback onDismiss;

  const TimerCompletedDialog({
    super.key,
    required this.timer,
    required this.onRestart,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Timer Finished'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.timer_off,
            size: 64,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(height: 16),
          Text(
            timer.title,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Duration: ${timer.formattedDuration}',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: onDismiss,
          child: const Text('Dismiss'),
        ),
        ElevatedButton(
          onPressed: onRestart,
          child: const Text('Restart'),
        ),
      ],
    );
  }
}
