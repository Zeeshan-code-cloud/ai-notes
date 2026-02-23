import 'dart:convert';

import 'package:http/http.dart' as http;

import 'youtube_transcript_service.dart';

class YoutubeTranscriptServiceImpl implements YoutubeTranscriptService {
  static const String _baseUrl =
      'https://www.youtube-transcript.io/api/transcripts';
  static const String _apiToken = '699c240b693eb44b708f9696';

  @override
  Future<String> fetchTranscript(String videoId) async {
    final http.Response response = await http.post(
      Uri.parse(_baseUrl),
      headers: <String, String>{
        'Authorization': 'Basic $_apiToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(<String, dynamic>{
        'ids': <String>[videoId],
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'YouTube transcript request failed with '
        'status code ${response.statusCode}',
      );
    }

    final dynamic data = jsonDecode(response.body);

    if (data is List && data.isNotEmpty) {
      final dynamic first = data.first;

      if (first is Map<String, dynamic>) {
        final dynamic directText = first['text'];
        if (directText is String && directText.isNotEmpty) {
          return directText;
        }

        final dynamic tracks = first['tracks'];
        if (tracks is List && tracks.isNotEmpty) {
          Map<String, dynamic>? chosenTrack;

          for (final dynamic t in tracks) {
            if (t is Map<String, dynamic> &&
                (t['language'] as String?) == 'English') {
              chosenTrack = t;
              break;
            }
          }

          chosenTrack ??= tracks.first as Map<String, dynamic>?;

          final dynamic transcriptList = chosenTrack?['transcript'];
          if (transcriptList is List && transcriptList.isNotEmpty) {
            final StringBuffer buffer = StringBuffer();

            for (final dynamic item in transcriptList) {
              if (item is Map<String, dynamic>) {
                final dynamic text = item['text'];
                if (text is String && text.isNotEmpty) {
                  if (buffer.isNotEmpty) {
                    buffer.write(' ');
                  }
                  buffer.write(text);
                }
              }
            }

            final String combined = buffer.toString().trim();
            if (combined.isNotEmpty) {
              return combined;
            }
          }
        }
      }
    }

    throw Exception('Unexpected YouTube transcript response format.');
  }
}

