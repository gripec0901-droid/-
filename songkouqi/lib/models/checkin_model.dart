class CheckIn {
  final int? id;
  final String type;
  final List<String> emotions;
  final String? content;
  final DateTime createdAt;
  final String? comfortPhrase;

  CheckIn({
    this.id,
    required this.type,
    required this.emotions,
    this.content,
    required this.createdAt,
    this.comfortPhrase,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'emotions': emotions,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'comfort_phrase': comfortPhrase,
    };
  }

  factory CheckIn.fromMap(Map<String, dynamic> map) {
    return CheckIn(
      id: map['id'] as int?,
      type: map['type'] as String,
      emotions: List<String>.from(map['emotions'] as List),
      content: map['content'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      comfortPhrase: map['comfort_phrase'] as String?,
    );
  }

  CheckIn copyWith({
    int? id,
    String? type,
    List<String>? emotions,
    String? content,
    DateTime? createdAt,
    String? comfortPhrase,
  }) {
    return CheckIn(
      id: id ?? this.id,
      type: type ?? this.type,
      emotions: emotions ?? this.emotions,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      comfortPhrase: comfortPhrase ?? this.comfortPhrase,
    );
  }
}
