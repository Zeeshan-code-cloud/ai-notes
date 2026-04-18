import 'dart:convert';
import 'dart:io';

import 'package:ai_meeting_notes/core/services/remote_config.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

abstract class GeminiService {
  Future<String> summarize(String text);
  Future<Map<String, dynamic>> summarizeWithInsights(String text);
  Future<String> chat(String prompt, String context);
  Future<String> translate(String text, String targetLanguage);
  Future<String> transcribeAudio(String filePath);
  Future<String> generateTitle(String summary);
}

class GeminiServiceImpl implements GeminiService {
  static const String _model = 'gemini-2.5-flash';
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent';

  String get _apiKey {
    final key = dotenv.env['GEMINI_API_KEY'];
    if (key == null || key.isEmpty) {
      throw Exception('GEMINI_API_KEY is missing in .env');
    }
    return key;
  }
  // final apiKey = RemoteConfigService.geminiApiKey;

  Uri get _uri => Uri.parse('$_baseUrl?key=$_apiKey');

  // =========================
  // 🔹 SUMMARIZE
  // =========================
  @override
  Future<String> summarize(String text) async {
    final prompt =
        """
You are an AI Meeting Assistant.

Summarize the following meeting transcript into:

1. Key Insights
2. Decisions Made
3. Action Items
4. Deadlines (if mentioned)

Keep it structured and professional.

Transcript:
$text
""";

    return _generateContent(prompt, temperature: 0.3);
  }

  @override
  Future<Map<String, dynamic>> summarizeWithInsights(String text) async {
    final prompt = """
You are an AI Meeting Assistant.

Summarize the following meeting transcript AND provide exactly 3 key insights.
Respond ONLY in JSON format with two keys:
1. "summary": A professional and detailed summary of the meeting.
2. "insights": An array of exactly 3 concise key insights strings.

Transcript:
$text
""";

    final response = await _generateContent(prompt, temperature: 0.3);

    // Clean potential markdown code blocks
    final cleanJson =
        response.replaceAll('```json', '').replaceAll('```', '').trim();

    try {
      final decoded = jsonDecode(cleanJson);
      return {
        "summary": decoded['summary']?.toString() ?? response,
        "insights": List<String>.from(decoded['insights'] ?? []),
      };
    } catch (e) {
      print('Failed to parse JSON response: $e');
      return {
        "summary": response,
        "insights": [
          "Key Action Items identified.",
          "Meeting goals reviewed.",
          "Next steps defined."
        ]
      };
    }
  }

  // =========================
  // 🔹 TRANSLATE
  // =========================
  @override
  Future<String> translate(String text, String targetLanguage) async {
    final prompt =
        """
Translate the following text into $targetLanguage.
Keep the same structure and tone.

$text
""";

    return _generateContent(prompt, temperature: 0.2);
  }

  // =========================
  // 🔹 CHAT WITH CONTEXT
  // =========================
  @override
  Future<String> chat(String prompt, String context) async {
    final fullPrompt =
        """
You are a helpful AI assistant.

You must ONLY answer questions related to the following meeting notes.
If the question is unrelated, politely refuse.

Meeting Notes:
$context

User Question:
$prompt
""";

    return _generateContent(fullPrompt, temperature: 0.5);
  }

  // =========================
  // 🔹 TRANSCRIBE AUDIO
  // =========================
  @override
  Future<String> transcribeAudio(String filePath) async {
    final file = File(filePath);

    if (!file.existsSync()) {
      throw Exception("Audio file not found.");
    }

    final bytes = await file.readAsBytes();
    final base64Data = base64Encode(bytes);

    String mimeType = 'audio/mpeg';
    if (filePath.endsWith('.wav')) {
      mimeType = 'audio/wav';
    } else if (filePath.endsWith('.m4a')) {
      mimeType = 'audio/mp4';
    }

    final response = await http
        .post(
          _uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            "contents": [
              {
                "parts": [
                  {
                    "text":
                        "Transcribe this audio file accurately. Do not summarize.",
                  },
                  {
                    "inline_data": {"mime_type": mimeType, "data": base64Data},
                  },
                ],
              },
            ],
            "generationConfig": {"temperature": 0.1, "maxOutputTokens": 4096},
          }),
        )
        .timeout(const Duration(seconds: 60));

    return _parseResponse(response, "Failed to transcribe audio");
  }

  @override
  Future<String> generateTitle(String summary) async {
    final prompt =
        """
Extract a concise title (2-4 words only) representing the main topic from the following summary. 
Return ONLY the title, no other text or punctuation.

Summary:
$summary
""";

    return _generateContent(prompt, temperature: 0.1);
  }

  // =========================
  // 🔹 CORE GENERATE FUNCTION
  // =========================
  Future<String> _generateContent(
    String prompt, {
    double temperature = 0.3,
  }) async {
    final response = await http
        .post(
          _uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            "contents": [
              {
                "parts": [
                  {"text": prompt},
                ],
              },
            ],
            "generationConfig": {
              "temperature": temperature,
              "topK": 40,
              "topP": 0.9,
              "maxOutputTokens": 4096,
            },
          }),
        )
        .timeout(const Duration(seconds: 60));

    return _parseResponse(response, "Failed to generate content");
  }

  // =========================
  // 🔹 SAFE RESPONSE PARSER
  // =========================
  String _parseResponse(http.Response response, String errorMessage) {
    if (response.statusCode != 200) {
      throw Exception(
        "$errorMessage: ${response.statusCode} - ${response.body}",
      );
    }

    final data = jsonDecode(response.body);

    final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'];

    if (text == null || text.toString().trim().isEmpty) {
      throw Exception("Gemini returned empty response.");
    }

    return text.toString().trim();
  }
}
