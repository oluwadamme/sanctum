// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bible_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BibleBook _$BibleBookFromJson(Map<String, dynamic> json) => BibleBook(
  id: json['id'] as String,
  name: json['name'] as String,
  chapters: (json['chapters'] as List<dynamic>)
      .map((e) => BibleChapter.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$BibleBookToJson(BibleBook instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'chapters': instance.chapters,
};

BibleChapter _$BibleChapterFromJson(Map<String, dynamic> json) => BibleChapter(
  number: (json['number'] as num).toInt(),
  verses: (json['verses'] as List<dynamic>)
      .map((e) => BibleVerse.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$BibleChapterToJson(BibleChapter instance) =>
    <String, dynamic>{'number': instance.number, 'verses': instance.verses};

BibleVerse _$BibleVerseFromJson(Map<String, dynamic> json) => BibleVerse(
  number: (json['number'] as num).toInt(),
  text: json['text'] as String,
);

Map<String, dynamic> _$BibleVerseToJson(BibleVerse instance) =>
    <String, dynamic>{'number': instance.number, 'text': instance.text};
