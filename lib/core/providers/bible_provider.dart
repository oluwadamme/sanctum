import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanctum/core/models/bible_models.dart';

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
  BibleNotifier() : super(const BibleState()) {
    loadBible();
  }

  /// Load Bible data from assets.
  Future<void> loadBible() async {
    state = state.copyWith(isLoading: true);
    try {
      final jsonString = await rootBundle.loadString('assets/bible/nkjv.json');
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
      
      state = state.copyWith(
        books: books,
        selectedBook: books.isNotEmpty ? books.first : null,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
      // Handle error (e.g., logger)
    }
  }

  void selectBook(BibleBook book) {
    state = state.copyWith(selectedBook: book, selectedChapter: 1);
  }

  void selectChapter(int chapter) {
    state = state.copyWith(selectedChapter: chapter);
  }

  void updateMinutesRead(int minutes) {
    state = state.copyWith(minutesReadToday: state.minutesReadToday + minutes);
  }
}

/// Provider for Bible state.
final bibleProvider = StateNotifierProvider<BibleNotifier, BibleState>((ref) {
  return BibleNotifier();
});
