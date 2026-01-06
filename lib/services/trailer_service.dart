import 'dart:convert';
import 'package:http/http.dart' as http;

class TrailerService {
  static const _apiKey = "09c92b4444e178498c7a514bdf5b8df5";
  static const _baseUrl = "https://api.themoviedb.org/3";

  static Future<String?> getYoutubeTrailerKey(int movieId) async {
    final url = Uri.parse("$_baseUrl/movie/$movieId/videos?api_key=$_apiKey");

    final res = await http.get(url);

    if (res.statusCode != 200) {
      print("❌ Trailer API error: ${res.statusCode}");
      return null;
    }

    final data = jsonDecode(res.body);
    final List results = data['results'];

    if (results.isEmpty) return null;

    // Ưu tiên trailer YouTube + official
    for (final v in results) {
      if (v['site'] == 'YouTube' &&
          v['type'] == 'Trailer' &&
          v['official'] == true) {
        return v['key'];
      }
    }

    // fallback: trailer YouTube thường
    for (final v in results) {
      if (v['site'] == 'YouTube' && v['type'] == 'Trailer') {
        return v['key'];
      }
    }

    return null;
  }
}
