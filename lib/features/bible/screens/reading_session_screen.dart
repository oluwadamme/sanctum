import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';

/// Bible reading session screen with timer.
class ReadingSessionScreen extends StatefulWidget {
  const ReadingSessionScreen({super.key});

  @override
  State<ReadingSessionScreen> createState() => _ReadingSessionScreenState();
}

class _ReadingSessionScreenState extends State<ReadingSessionScreen> {
  Timer? _timer;
  int _elapsedSeconds = 0;
  final bool _isActive = true;
  final int _targetMinutes = 15;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isActive) {
        setState(() {
          _elapsedSeconds++;
        });
      }
    });
  }

  void _onComplete() {
    _timer?.cancel();
    // Show completion dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Session Complete'),
        content: Text(
          'You read for ${_elapsedSeconds ~/ 60} minutes and ${_elapsedSeconds % 60} seconds.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.go('/');
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  double get _progress {
    final targetSeconds = _targetMinutes * 60;
    return (_elapsedSeconds / targetSeconds).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final hasReachedGoal = _elapsedSeconds >= _targetMinutes * 60;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            // Confirm exit if session is active
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Exit Session?'),
                content: const Text(
                  'Your progress will not be saved if you exit now.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.pop();
                    },
                    child: const Text('Exit'),
                  ),
                ],
              ),
            );
          },
        ),
        title: const Text('Reading Session'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Timer display
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    // Circular progress
                    SizedBox(
                      width: 200,
                      height: 200,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 180,
                            height: 180,
                            child: CircularProgressIndicator(
                              value: _progress,
                              strokeWidth: 12,
                              backgroundColor: AppTheme.secondary.withValues(alpha: 0.2),
                              valueColor: AlwaysStoppedAnimation(
                                hasReachedGoal ? AppTheme.success : AppTheme.primary,
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _formatTime(_elapsedSeconds),
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 40,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'of $_targetMinutes min goal',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (hasReachedGoal)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.success.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: AppTheme.success,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Goal reached!',
                              style: TextStyle(
                                color: AppTheme.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Placeholder reading content
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Genesis 1',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '1 In the beginning God created the heaven and the earth.\n\n'
                          '2 And the earth was without form, and void; and darkness was upon the face of the deep. '
                          'And the Spirit of God moved upon the face of the waters.\n\n'
                          '3 And God said, Let there be light: and there was light.\n\n'
                          '4 And God saw the light, that it was good: and God divided the light from the darkness.\n\n'
                          '5 And God called the light Day, and the darkness he called Night. '
                          'And the evening and the morning were the first day.',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                height: 1.8,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Complete button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: hasReachedGoal ? _onComplete : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        hasReachedGoal ? AppTheme.success : AppTheme.secondary,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                  child: Text(
                    hasReachedGoal ? 'Complete Session' : 'Keep Reading...',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
