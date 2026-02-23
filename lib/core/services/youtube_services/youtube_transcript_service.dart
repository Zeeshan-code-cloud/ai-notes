import 'package:http/http.dart' as http;

abstract class YoutubeTranscriptService {
  Future<String> fetchTranscript(String videoId);
}

