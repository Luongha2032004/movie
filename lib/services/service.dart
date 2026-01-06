// ignore: depend_on_referenced_packages
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:moive_api/model/model.dart';

const apiKey = "09c92b4444e178498c7a514bdf5b8df5";

class APIservices {
  final String baseUrl = "https://api.themoviedb.org/3";

  // for nowShowing movies (supports paging)
  Future<List<Movie>> getNowShowing({int page = 1}) async {
    final uri = Uri.parse(
      "$baseUrl/movie/now_playing?api_key=$apiKey&language=en-US&page=$page",
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body)['results'];
      return data.map((movie) => Movie.fromMap(movie)).toList();
    } else {
      throw Exception(
        "Failed to load now showing (status: ${response.statusCode})",
      );
    }
  }

  // for upcoming movies (supports paging)
  Future<List<Movie>> getUpComing({int page = 1}) async {
    final uri = Uri.parse(
      "$baseUrl/movie/upcoming?api_key=$apiKey&language=en-US&page=$page",
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body)['results'];
      return data.map((movie) => Movie.fromMap(movie)).toList();
    } else {
      throw Exception(
        "Failed to load upcoming (status: ${response.statusCode})",
      );
    }
  }

  // for popular movies (supports paging)
  Future<List<Movie>> getPopular({int page = 1}) async {
    final uri = Uri.parse(
      "$baseUrl/movie/popular?api_key=$apiKey&language=en-US&page=$page",
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body)['results'];
      return data.map((movie) => Movie.fromMap(movie)).toList();
    } else {
      throw Exception(
        "Failed to load popular (status: ${response.statusCode})",
      );
    }
  }

  // search movies (uses your apiKey constant)
  Future<List<Movie>> searchMovies({
    required String query,
    int page = 1,
  }) async {
    final q = query.trim();
    if (q.isEmpty) return <Movie>[];

    final uri = Uri.parse(
      "$baseUrl/search/movie?api_key=$apiKey&language=en-US&query=${Uri.encodeComponent(q)}&page=$page&include_adult=false",
    );

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonBody = jsonDecode(response.body);
      final List<dynamic> results = jsonBody['results'] ?? [];
      return results.map((e) => Movie.fromMap(e)).toList();
    } else {
      throw Exception("Search failed (status: ${response.statusCode})");
    }
  }
}
