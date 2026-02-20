class MoodRecord {
  final String tag;
  final String content;
  final DateTime time;
  final String period;

  MoodRecord({
    required this.tag,
    required this.content,
    required this.time,
    required this.period,
  });

  Map<String, dynamic> toJson() {
    return {
      'tag': tag,
      'content': content,
      'time': time.toIso8601String(),
      'period': period,
    };
  }

  factory MoodRecord.fromJson(Map<String, dynamic> json) {
    return MoodRecord(
      tag: json['tag'],
      content: json['content'],
      time: DateTime.parse(json['time']),
      period: json['period'],
    );
  }
}
