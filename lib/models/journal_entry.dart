import 'media_attachment.dart';

class TodoItem {
  String text;
  bool isDone;

  TodoItem({required this.text, this.isDone = false});

  Map<String, dynamic> toMap() => {'text': text, 'isDone': isDone};

  factory TodoItem.fromMap(Map<String, dynamic> map) => TodoItem(
    text: map['text'] as String? ?? '',
    isDone: map['isDone'] as bool? ?? false,
  );

  TodoItem copyWith({String? text, bool? isDone}) => TodoItem(
    text: text ?? this.text,
    isDone: isDone ?? this.isDone,
  );
}

class JournalEntry {
  static const _sentinel = Object();

  final String id;
  final String bookId;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isPinned;
  final List<String> tags;
  final int mood;
  final int importance;
  final String? fontFamily;
  final double fontSize;
  final String? textColor;
  final String? backgroundColor;
  final String? backgroundImage;
  final List<TodoItem> todos;
  final List<MediaAttachment> media;
  final List<String> images;
  final List<String> recordings;

  JournalEntry({
    required this.id,
    required this.bookId,
    this.title = '',
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.isPinned = false,
    this.tags = const [],
    this.mood = 3,
    this.importance = 0,
    this.fontFamily,
    this.fontSize = 16.0,
    this.textColor,
    this.backgroundColor,
    this.backgroundImage,
    this.todos = const [],
    this.media = const [],
    this.images = const [],
    this.recordings = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookId': bookId,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isPinned': isPinned,
      'tags': tags,
      'mood': mood,
      'importance': importance,
      'fontFamily': fontFamily,
      'fontSize': fontSize,
      'textColor': textColor,
      'backgroundColor': backgroundColor,
      'backgroundImage': backgroundImage,
      'todos': todos.map((t) => t.toMap()).toList(),
      'media': media.map((m) => m.toMap()).toList(),
      'images': images,
      'recordings': recordings,
    };
  }

  factory JournalEntry.fromMap(Map<String, dynamic> map) {
    return JournalEntry(
      id: map['id'] as String,
      bookId: map['bookId'] as String,
      title: map['title'] as String? ?? '',
      content: map['content'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      isPinned: map['isPinned'] as bool? ?? false,
      tags: List<String>.from(map['tags'] ?? []),
      mood: map['mood'] as int? ?? 3,
      importance: map['importance'] as int? ?? 0,
      fontFamily: map['fontFamily'] as String?,
      fontSize: (map['fontSize'] as num?)?.toDouble() ?? 16.0,
      textColor: map['textColor'] as String?,
      backgroundColor: map['backgroundColor'] as String?,
      backgroundImage: map['backgroundImage'] as String?,
      todos: (map['todos'] as List<dynamic>?)
              ?.map((e) => TodoItem.fromMap(Map<String, dynamic>.from(e)))
              .toList() ?? [],
      media: (map['media'] as List<dynamic>?)
              ?.map((e) => MediaAttachment.fromMap(Map<String, dynamic>.from(e)))
              .toList() ?? [],
      images: List<String>.from(map['images'] ?? []),
      recordings: List<String>.from(map['recordings'] ?? []),
    );
  }

  JournalEntry copyWith({
    String? id,
    String? bookId,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isPinned,
    List<String>? tags,
    int? mood,
    int? importance,
    Object? fontFamily = _sentinel,
    double? fontSize,
    Object? textColor = _sentinel,
    Object? backgroundColor = _sentinel,
    Object? backgroundImage = _sentinel,
    List<TodoItem>? todos,
    List<MediaAttachment>? media,
    List<String>? images,
    List<String>? recordings,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
      tags: tags ?? this.tags,
      mood: mood ?? this.mood,
      importance: importance ?? this.importance,
      fontFamily: fontFamily == _sentinel ? this.fontFamily : fontFamily as String?,
      fontSize: fontSize ?? this.fontSize,
      textColor: textColor == _sentinel ? this.textColor : textColor as String?,
      backgroundColor: backgroundColor == _sentinel ? this.backgroundColor : backgroundColor as String?,
      backgroundImage: backgroundImage == _sentinel ? this.backgroundImage : backgroundImage as String?,
      todos: todos ?? this.todos,
      media: media ?? this.media,
      images: images ?? this.images,
      recordings: recordings ?? this.recordings,
    );
  }
}