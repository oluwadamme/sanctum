import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sanctum/core/models/rule.dart';
import 'package:sanctum/core/providers/rules_engine_provider.dart';
import 'package:sanctum/core/providers/bible_provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/providers/prayer_provider.dart';
import '../../../core/providers/user_provider.dart';

/// Prayer session screen with timer, manual prompts, and journaling.
class PrayerSessionScreen extends ConsumerStatefulWidget {
  const PrayerSessionScreen({super.key});

  @override
  ConsumerState<PrayerSessionScreen> createState() => _PrayerSessionScreenState();
}

class _PrayerSessionScreenState extends ConsumerState<PrayerSessionScreen> {
  Timer? _timer;
  int _elapsedSeconds = 0;
  final bool _isActive = true;
  final PageController _pageController = PageController();
  final TextEditingController _notesController = TextEditingController();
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
    _pageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isActive) {
        setState(() {
          _elapsedSeconds++;
        });
        
        // Update minutes read in provider every minute
        if (_elapsedSeconds > 0 && _elapsedSeconds % 60 == 0) {
          ref.read(prayerProvider.notifier).updateMinutesPrayed(1);
          _checkGoalReached();
        }
      }
    });
  }

  void _checkGoalReached() {
    final bibleState = ref.read(bibleProvider);
    final prayerState = ref.read(prayerProvider);
    if (bibleState.isDailyGoalReached && prayerState.isDailyGoalReached) {
      ref.read(rulesEngineProvider.notifier).evaluateTrigger(RuleTrigger.sessionCompleted);
    }
  }

  void _onComplete() {
    _timer?.cancel();
    // Trigger rule evaluation for session completion
    ref.read(rulesEngineProvider.notifier).evaluateTrigger(RuleTrigger.sessionCompleted);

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
            onPressed: () async {
              await ref.read(prayerProvider.notifier).saveCurrentEntry(_elapsedSeconds);
              if (context.mounted) {
                Navigator.of(context).pop();
                context.go('/');
              }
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

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final targetMinutes = user?.settings.dailyPrayerMinutes ?? 10;
    final hasReachedGoal = _elapsedSeconds >= targetMinutes * 60;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) {
                final hasNotes = _notesController.text.trim().isNotEmpty;
                return AlertDialog(
                  title: const Text('Exit Prayer?'),
                  content: Text(
                    hasNotes
                        ? 'You have notes in your journal. Would you like to save them before exiting?'
                        : 'Your progress will not be saved if you exit now.',
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                    if (hasNotes || _elapsedSeconds >= 30)
                      TextButton(
                        onPressed: () async {
                          await ref.read(prayerProvider.notifier).saveCurrentEntry(_elapsedSeconds);
                          if (context.mounted) {
                            Navigator.of(context).pop();
                            context.pop();
                          }
                        },
                        child: const Text('Save & Exit'),
                      ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        context.pop();
                      },
                      child: Text(hasNotes || _elapsedSeconds >= 30 ? 'Exit without Saving' : 'Exit'),
                    ),
                  ],
                );
              },
            );
          },
        ),
        title: Column(
          children: [
            const Text('Prayer Session', style: TextStyle(fontSize: 14)),
            Text(
              '${_formatTime(_elapsedSeconds)} / ${targetMinutes}m',
              style: const TextStyle(fontSize: 12, color: AppTheme.primary, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => context.push('/prayer/history'),
            tooltip: 'Prayer History',
          ),
          IconButton(
            icon: const Icon(Icons.menu_book_outlined),
            onPressed: () => context.push('/bible'),
            tooltip: 'Read Bible',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 100,
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _prayerPrompts.length,
                      onPageChanged: (index) {
                        setState(() {
                          _currentPromptIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.format_quote, color: AppTheme.accent.withValues(alpha: 0.6), size: 28),
                            Text(
                              _prayerPrompts[index],
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                height: 1.5,
                                fontStyle: FontStyle.italic,
                                color: AppTheme.textPrimary.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _prayerPrompts.length,
                        (index) => Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index == _currentPromptIndex
                                ? AppTheme.primary
                                : AppTheme.secondary.withValues(alpha: 0.2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Journaling section
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  border: Border.all(color: AppTheme.primary.withValues(alpha: 0.05)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.edit_note, size: 20, color: AppTheme.primary.withValues(alpha: 0.6)),
                        const SizedBox(width: 8),
                        Text(
                          'Prayer Journal',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        Text(
                          '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: AppTheme.textHint, fontWeight: FontWeight.normal),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: TextField(
                        controller: _notesController,
                        maxLines: null,
                        expands: true,
                        decoration: InputDecoration(
                          hintText: 'Pour out your heart here...',
                          hintStyle: TextStyle(color: AppTheme.textHint.withValues(alpha: 0.5), fontSize: 15),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                        style: const TextStyle(fontSize: 16, height: 1.6),
                        onChanged: (value) => ref.read(prayerProvider.notifier).updateSessionNotes(value),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: hasReachedGoal ? _onComplete : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: hasReachedGoal ? AppTheme.success : AppTheme.secondary.withValues(alpha: 0.3),
              padding: const EdgeInsets.symmetric(vertical: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            child: Text(
              hasReachedGoal ? 'Complete Prayer' : 'Continue Praying...',
              style: TextStyle(
                color: hasReachedGoal ? Colors.white : AppTheme.textSecondary,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
