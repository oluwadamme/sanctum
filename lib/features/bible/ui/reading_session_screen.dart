import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sanctum/core/models/rule.dart';
import 'package:sanctum/core/providers/rules_engine_provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/providers/bible_provider.dart';
import '../../../core/providers/prayer_provider.dart';
import '../../../core/providers/user_provider.dart';
import '../../../core/models/bible_models.dart';

/// Bible reading session screen with timer.
class ReadingSessionScreen extends ConsumerStatefulWidget {
  const ReadingSessionScreen({super.key});

  @override
  ConsumerState<ReadingSessionScreen> createState() => _ReadingSessionScreenState();
}

class _ReadingSessionScreenState extends ConsumerState<ReadingSessionScreen> {
  Timer? _timer;
  int _elapsedSeconds = 0;
  final bool _isActive = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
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
          ref.read(bibleProvider.notifier).updateMinutesRead(1);
          
          // Check if goal reached to trigger unlock rules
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

  void _onChapterChange() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  void _onComplete() {
    _timer?.cancel();
    // Final update for partial minutes
    final remainingSeconds = _elapsedSeconds % 60;
    if (remainingSeconds > 30) {
      // Round up
      ref.read(bibleProvider.notifier).updateMinutesRead(1);
    }

    // Trigger rule evaluation for session completion
    ref.read(rulesEngineProvider.notifier).evaluateTrigger(RuleTrigger.sessionCompleted);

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

  double _calculateProgress(int targetMinutes) {
    if (targetMinutes == 0) return 0.0;
    final targetSeconds = targetMinutes * 60;
    return (_elapsedSeconds / targetSeconds).clamp(0.0, 1.0);
  }

  void _showBookSelection() {
    context.push('/bible');
  }

  void _showVersionSwitcher() {
    final user = ref.read(userProvider);
    final currentVersion = user?.settings.preferredTranslation ?? 'nkjv';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Switch Translation', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            ...[
              ('nkjv', 'New King James Version'),
              ('nlt', 'New Living Translation'),
              ('esv', 'English Standard Version'),
              ('niv', 'New International Version'),
            ].map(
              (v) => ListTile(
                title: Text(v.$2),
                trailing: currentVersion == v.$1 ? const Icon(Icons.check_circle, color: AppTheme.primary) : null,
                onTap: () {
                  final settings = user!.settings.copyWith(preferredTranslation: v.$1);
                  ref.read(userProvider.notifier).updateSettings(settings);
                  ref.read(bibleProvider.notifier).reloadBible(v.$1);
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bibleState = ref.watch(bibleProvider);
    final user = ref.watch(userProvider);

    final selectedBook = bibleState.selectedBook;
    final selectedChapterNum = bibleState.selectedChapter;
    final targetMinutes = user?.settings.dailyBibleMinutes ?? 15;
    final currentVersion = user?.settings.preferredTranslation?.toUpperCase() ?? 'NKJV';

    final hasReachedGoal = _elapsedSeconds >= targetMinutes * 60;

    // Get verses for current chapter
    final currentChapter = selectedBook?.chapters.firstWhere(
      (c) => c.number == selectedChapterNum,
      orElse: () => const BibleChapter(number: 1, verses: []),
    );
    final verses = currentChapter?.verses ?? [];

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Exit Session?'),
                content: const Text('Your progress will not be saved if you exit now.'),
                actions: [
                  TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.go('/');
                    },
                    child: const Text('Exit'),
                  ),
                ],
              ),
            );
          },
        ),
        title: Column(
          children: [
            const Text('Reading Session', style: TextStyle(fontSize: 14)),
            Text(
              '${_formatTime(_elapsedSeconds)} / ${targetMinutes}m',
              style: const TextStyle(fontSize: 12, color: AppTheme.primary, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _showVersionSwitcher,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                currentVersion,
                style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 11),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Fixed Navigation Header
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: AppTheme.primary),
                    onPressed: () {
                      ref.read(bibleProvider.notifier).previousChapter();
                      _onChapterChange();
                    },
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: _showBookSelection,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              '${selectedBook?.name ?? 'Genesis'} $selectedChapterNum',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.edit_note, size: 18, color: AppTheme.primary.withValues(alpha: 0.6)),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: AppTheme.primary),
                    onPressed: () {
                      ref.read(bibleProvider.notifier).nextChapter();
                      _onChapterChange();
                    },
                  ),
                ],
              ),
            ),

            // Progress Bar (Subtle)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: LinearProgressIndicator(
                value: _calculateProgress(targetMinutes),
                minHeight: 2,
                backgroundColor: AppTheme.secondary.withValues(alpha: 0.1),
                valueColor: AlwaysStoppedAnimation(hasReachedGoal ? AppTheme.success : AppTheme.primary),
              ),
            ),
            const SizedBox(height: 8),

            // Reading content - Expanded
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppTheme.surface),
                child: bibleState.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView(
                        controller: _scrollController,
                        children: [
                          const SizedBox(height: 8),
                          if (verses.isEmpty)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.only(top: 40),
                                child: Text('No verses found for this chapter.'),
                            ),
                            )
                          else
                            Text.rich(
                              TextSpan(
                                children: verses
                                    .map(
                                      (v) => TextSpan(
                                        children: [
                                          WidgetSpan(
                                            child: Padding(
                                              padding: const EdgeInsets.only(right: 8),
                                              child: Text(
                                                '${v.number}',
                                                style: TextStyle(
                                                  color: AppTheme.primary.withValues(alpha: 0.6),
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                          ),
                                          TextSpan(
                                            text: '${v.text}\n\n',
                                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                              height: 1.7,
                                              fontSize: 15,
                                              color: AppTheme.textPrimary.withValues(alpha: 0.85),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                    .toList(),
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
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: hasReachedGoal ? _onComplete : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        hasReachedGoal ? AppTheme.success : AppTheme.secondary.withValues(alpha: 0.5),
              padding: const EdgeInsets.symmetric(vertical: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
              hasReachedGoal ? 'Complete Session' : 'Continue Reading...',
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
