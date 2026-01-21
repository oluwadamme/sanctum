import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanctum/core/models/bible_models.dart';
import 'package:sanctum/core/models/user_settings.dart';
import 'package:sanctum/core/providers/user_provider.dart';
import 'package:sanctum/core/services/hive_service.dart';

/// State for the Bible feature.
class BibleState {
  final List<BibleBook> books;
  final BibleBook? selectedBook;
  final int selectedChapter;
  final bool isLoading;
  final int dailyGoalMinutes;
  final int minutesReadToday;

  const BibleState({
    this.books = const [],
    this.selectedBook,
    this.selectedChapter = 1,
    this.isLoading = false,
    this.dailyGoalMinutes = 15,
    this.minutesReadToday = 0,
  });

  bool get isDailyGoalReached => minutesReadToday >= dailyGoalMinutes;

  BibleState copyWith({
    List<BibleBook>? books,
    BibleBook? selectedBook,
    int? selectedChapter,
    bool? isLoading,
    int? dailyGoalMinutes,
    int? minutesReadToday,
  }) {
    return BibleState(
      books: books ?? this.books,
      selectedBook: selectedBook ?? this.selectedBook,
      selectedChapter: selectedChapter ?? this.selectedChapter,
      isLoading: isLoading ?? this.isLoading,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      minutesReadToday: minutesReadToday ?? this.minutesReadToday,
    );
  }
}

/// Notifier for managing Bible state and loading data.
class BibleNotifier extends StateNotifier<BibleState> {
  final HiveService _storage;

  BibleNotifier(this._storage) : super(const BibleState()) {
    _loadProgress();
    loadBible();
  }

  void _loadProgress() {
    final minutes = _storage.load<int>('bible_minutes_today', (json) => json['value'] as int);
    if (minutes != null) {
      state = state.copyWith(minutesReadToday: minutes);
    }
  }

  /// Load Bible data from assets.
  Future<void> loadBible({String version = 'nkjv'}) async {
    state = state.copyWith(isLoading: true);
    try {
      final jsonString = await rootBundle.loadString('assets/bible/$version.json');
      final Map<String, dynamic> data = jsonDecode(jsonString);
      
      final List<BibleBook> books = [];
      
      data.forEach((bookName, chaptersMap) {
        final List<BibleChapter> chapters = [];
        (chaptersMap as Map<String, dynamic>).forEach((chapterNum, versesMap) {
          final List<BibleVerse> verses = [];
          (versesMap as Map<String, dynamic>).forEach((verseNum, verseText) {
            verses.add(BibleVerse(
              number: int.parse(verseNum),
              text: verseText as String,
            ));
          });
          verses.sort((a, b) => a.number.compareTo(b.number));
          
          chapters.add(BibleChapter(
            number: int.parse(chapterNum),
            verses: verses,
          ));
        });
        chapters.sort((a, b) => a.number.compareTo(b.number));
        
        books.add(BibleBook(
          id: bookName.toLowerCase().replaceAll(' ', '_'),
          name: bookName,
          chapters: chapters,
        ));
      });
      
      // Sort books according to canonical Bible order
      const canonicalOrder = [
        "Genesis", "Exodus", "Leviticus", "Numbers", "Deuteronomy", "Joshua", "Judges", "Ruth",
        "1 Samuel", "2 Samuel", "1 Kings", "2 Kings", "1 Chronicles", "2 Chronicles", "Ezra", "Nehemiah",
        "Esther", "Job", "Psalms", "Proverbs", "Ecclesiastes", "Song of Solomon", "Isaiah", "Jeremiah",
        "Lamentations", "Ezekiel", "Daniel", "Hosea", "Joel", "Amos", "Obadiah", "Jonah", "Micah",
        "Nahum", "Habakkuk", "Zephaniah", "Haggai", "Zechariah", "Malachi",
        "Matthew", "Mark", "Luke", "John", "Acts", "Romans", "1 Corinthians", "2 Corinthians",
        "Galatians", "Ephesians", "Philippians", "Colossians", "1 Thessalonians", "2 Thessalonians",
        "1 Timothy", "2 Timothy", "Titus", "Philemon", "Hebrews", "James", "1 Peter", "2 Peter",
        "1 John", "2 John", "3 John", "Jude", "Revelation"
      ];
      
      books.sort((a, b) {
        final indexA = canonicalOrder.indexOf(a.name);
        final indexB = canonicalOrder.indexOf(b.name);
        // If not found in canonical list, put it at the end
        if (indexA == -1) return 1;
        if (indexB == -1) return -1;
        return indexA.compareTo(indexB);
      });
      
      // Keep selection if possible when switching versions
      BibleBook? newSelectedBook;
      if (state.selectedBook != null) {
        newSelectedBook = books.firstWhere((b) => b.name == state.selectedBook!.name, orElse: () => books.first);
      } else {
        newSelectedBook = books.isNotEmpty ? books.first : null;
      }

      state = state.copyWith(
        books: books,
        selectedBook: newSelectedBook,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  void reloadBible(String version) {
    loadBible(version: version);
  }

  void syncWithSettings(UserSettings settings) {
    state = state.copyWith(dailyGoalMinutes: settings.dailyBibleMinutes);
  }

  void selectBook(BibleBook book) {
    state = state.copyWith(selectedBook: book, selectedChapter: 1);
  }

  void selectChapter(int chapter) {
    state = state.copyWith(selectedChapter: chapter);
  }

  void nextChapter() {
    if (state.selectedBook == null) return;

    if (state.selectedChapter < state.selectedBook!.chapters.length) {
      state = state.copyWith(selectedChapter: state.selectedChapter + 1);
    } else {
      // Go to next book
      final currentIndex = state.books.indexWhere((b) => b.id == state.selectedBook!.id);
      if (currentIndex != -1 && currentIndex < state.books.length - 1) {
        final nextBook = state.books[currentIndex + 1];
        state = state.copyWith(selectedBook: nextBook, selectedChapter: 1);
      }
    }
  }

  void previousChapter() {
    if (state.selectedBook == null) return;

    if (state.selectedChapter > 1) {
      state = state.copyWith(selectedChapter: state.selectedChapter - 1);
    } else {
      // Go to previous book
      final currentIndex = state.books.indexWhere((b) => b.id == state.selectedBook!.id);
      if (currentIndex != -1 && currentIndex > 0) {
        final prevBook = state.books[currentIndex - 1];
        state = state.copyWith(selectedBook: prevBook, selectedChapter: prevBook.chapters.length);
      }
    }
  }

  Future<void> updateMinutesRead(int minutes) async {
    final total = state.minutesReadToday + minutes;
    state = state.copyWith(minutesReadToday: total);
    await _storage.save('bible_minutes_today', total, (val) => {'value': val});
  }
}

/// Provider for Bible state.
final bibleProvider = StateNotifierProvider<BibleNotifier, BibleState>((ref) {
  final storage = ref.watch(hiveServiceProvider);
  final notifier = BibleNotifier(storage);

  // Re-load Bible if translation changes in settings
  ref.listen(userProvider, (previous, next) {
    if (next != null) {
      final oldTranslation = previous?.settings.preferredTranslation;
      final newTranslation = next.settings.preferredTranslation;

      if (oldTranslation != newTranslation) {
        notifier.reloadBible(newTranslation ?? 'NKJV');
      }

      // Also sync goals
      notifier.syncWithSettings(next.settings);
    }
  }, fireImmediately: true);

  return notifier;
});
