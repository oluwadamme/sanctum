import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';

/// Prayer session screen with timer and optional prompts.
class PrayerSessionScreen extends StatefulWidget {
  const PrayerSessionScreen({super.key});

  @override
  State<PrayerSessionScreen> createState() => _PrayerSessionScreenState();
}

class _PrayerSessionScreenState extends State<PrayerSessionScreen> {
  Timer? _timer;
  int _elapsedSeconds = 0;
  final bool _isActive = true;
  final int _targetMinutes = 10;
  int _currentPromptIndex = 0;

  static const _prayerPrompts = [
    'Take a moment to be still and aware of God\'s presence.',
    'Thank God for His blessings in your life.',
    'Confess anything that has been on your heart.',
    'Pray for others - family, friends, and those in need.',
    'Surrender your plans and desires to God.',
    'Listen quietly for God\'s guidance.',
  ];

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
          // Change prompt every 2 minutes
          if (_elapsedSeconds % 120 == 0 &&
              _currentPromptIndex < _prayerPrompts.length - 1) {
            _currentPromptIndex++;
          }
        });
      }
    });
  }

  void _onComplete() {
    _timer?.cancel();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.favorite, color: AppTheme.success),
            const SizedBox(width: 8),
            const Text('Well Done'),
          ],
        ),
        content: Text(
          'You spent ${_elapsedSeconds ~/ 60} minutes in prayer.\n\nMay your day be blessed.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.go('/');
            },
            child: const Text('Amen'),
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
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Exit Prayer?'),
                content: const Text(
                  'Your progress will not be saved if you exit now.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Continue Praying'),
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
        title: const Text('Prayer'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),

              // Timer circle
              Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primary.withValues(alpha: 0.1),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: CircularProgressIndicator(
                        value: _progress,
                        strokeWidth: 8,
                        backgroundColor: Colors.transparent,
                        valueColor: AlwaysStoppedAnimation(
                          hasReachedGoal ? AppTheme.success : AppTheme.primary,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.self_improvement,
                          size: 48,
                          color: AppTheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _formatTime(_elapsedSeconds),
                          style: Theme.of(context)
                              .textTheme
                              .headlineLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),

              // Prayer prompt
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                child: Container(
                  key: ValueKey(_currentPromptIndex),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.format_quote,
                        color: AppTheme.accent,
                        size: 32,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _prayerPrompts[_currentPromptIndex],
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              height: 1.6,
                              fontStyle: FontStyle.italic,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Prompt navigation dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _prayerPrompts.length,
                  (index) => Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: index == _currentPromptIndex
                          ? AppTheme.primary
                          : AppTheme.secondary.withValues(alpha: 0.3),
                    ),
                  ),
                ),
              ),

              const Spacer(),

              // Goal indicator
              if (hasReachedGoal)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle, color: AppTheme.success),
                      const SizedBox(width: 8),
                      Text(
                        'Goal reached! You may finish when ready.',
                        style: TextStyle(
                          color: AppTheme.success,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),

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
                    hasReachedGoal ? 'Complete Prayer' : 'Continue Praying...',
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
