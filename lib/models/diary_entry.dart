import 'dart:convert';

class DiaryEntry {
  final String id;
  final String title;
  final String body;
  final DateTime date;
  final String mood;
  final List<String> tags;

  DiaryEntry({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    required this.mood,
    required this.tags,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'date': date.toIso8601String(),
      'mood': mood,
      'tags': jsonEncode(tags),
    };
  }

  factory DiaryEntry.fromMap(Map<String, dynamic> map) {
    return DiaryEntry(
      id: map['id'],
      title: map['title'],
      body: map['body'],
      date: DateTime.parse(map['date']),
      mood: map['mood'],
      tags: List<String>.from(jsonDecode(map['tags'])),
    );
  }

  DiaryEntry copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? date,
    String? mood,
    List<String>? tags,
  }) {
    return DiaryEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      date: date ?? this.date,
      mood: mood ?? this.mood,
      tags: tags ?? this.tags,
    );
  }
}
