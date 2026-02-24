import 'dart:convert';
import 'package:http/http.dart' as http;

abstract class OpenRouterService {
  Future<String> summarize(String text);
  Future<String> chat(String prompt, String context);
}

class OpenRouterServiceImpl implements OpenRouterService {
  static const String _baseUrl =
      'https://openrouter.ai/api/v1/chat/completions';
  static const String _apiKey =
      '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';
  static const String _model =
      'google/gemini-2.0-flash-lite-preview-02-05:free';

  @override
  Future<String> summarize(String text) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
        'HTTP-Referer': 'https://github.com/hafiz-macbook/AiMeetingNotes',
        'X-Title': 'AI Meeting Notes',
      },
      body: jsonEncode({
        'model': _model,
        'messages': [
          {
            'role': 'system',
            'content':
                'You are an expert summarizer. Provide a concise and clear summary of the provided meeting notes or text. Focus on key insights and action items.',
          },
          {
            'role': 'user',
            'content': 'Please summarize the following text:\n\n$text',
          },
        ],
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'];
    } else {
      throw Exception('Failed to summarize text: ${response.body}');
    }
  }

  @override
  Future<String> chat(String prompt, String context) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
        'HTTP-Referer': 'https://github.com/hafiz-macbook/AiMeetingNotes',
        'X-Title': 'AI Meeting Notes',
      },
      body: jsonEncode({
        'model': _model,
        'messages': [
          {
            'role': 'system',
            'content':
                'You are a helpful AI assistant. You must ONLY answer questions related to the following context. If the user asks something outside this context, politely inform them that you can only discuss the provided meeting notes.\n\nContext: $context',
          },
          {'role': 'user', 'content': prompt},
        ],
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'];
    } else {
      throw Exception('Failed to chat: ${response.body}');
    }
  }
}
