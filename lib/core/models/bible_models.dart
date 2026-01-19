import 'package:json_annotation/json_annotation.dart';

part 'bible_models.g.dart';

@JsonSerializable()
class BibleBook {
  final String id;
  final String name;
  final List<BibleChapter> chapters;

  const BibleBook({
    required this.id,
    required this.name,
    required this.chapters,
  });

  factory BibleBook.fromJson(Map<String, dynamic> json) => _$BibleBookFromJson(json);
  Map<String, dynamic> toJson() => _$BibleBookToJson(this);
}

@JsonSerializable()
class BibleChapter {
  final int number;
  final List<BibleVerse> verses;

  const BibleChapter({
    required this.number,
    required this.verses,
  });

  factory BibleChapter.fromJson(Map<String, dynamic> json) => _$BibleChapterFromJson(json);
  Map<String, dynamic> toJson() => _$BibleChapterToJson(this);
}

@JsonSerializable()
class BibleVerse {
  final int number;
  final String text;

  const BibleVerse({
    required this.number,
    required this.text,
  });

  factory BibleVerse.fromJson(Map<String, dynamic> json) => _$BibleVerseFromJson(json);
  Map<String, dynamic> toJson() => _$BibleVerseToJson(this);
}
