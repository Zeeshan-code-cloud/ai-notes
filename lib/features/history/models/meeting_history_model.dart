import 'dart:convert';

enum MeetingType { recording, upload, generated }

class MeetingHistoryModel {
  final String id;
  final String title;
  final String summary;
  final String fullTranscript;
  final List<String>? keyInsights;
  final DateTime createdAt;
  final MeetingType type;
  final String iconType;

  MeetingHistoryModel({
    required this.id,
    required this.title,
    required this.summary,
    required this.fullTranscript,
    this.keyInsights,
    required this.createdAt,
    required this.type,
    required this.iconType,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'summary': summary,
      'fullTranscript': fullTranscript,
      'keyInsights': keyInsights,
      'createdAt': createdAt.toIso8601String(),
      'type': type.name,
      'iconType': iconType,
    };
  }

  factory MeetingHistoryModel.fromMap(Map<String, dynamic> map) {
    return MeetingHistoryModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      summary: map['summary'] ?? '',
      fullTranscript: map['fullTranscript'] ?? '',
      keyInsights: map['keyInsights'] != null
          ? List<String>.from(map['keyInsights'])
          : null,
      createdAt: DateTime.parse(map['createdAt']),
      type: MeetingType.values.byName(map['type']),
      iconType: map['iconType'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory MeetingHistoryModel.fromJson(String source) =>
      MeetingHistoryModel.fromMap(json.decode(source));
}
