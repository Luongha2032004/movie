import 'dart:async';
import 'dart:math';
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import 'package:moive_api/model/model.dart';
import 'package:moive_api/services/service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'movie_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final APIservices _api = APIservices();
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  List<Movie> results = [];
  int page = 1;
  bool loading = false;
  bool hasMore = true;
  String currentQuery = '';

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !loading &&
          hasMore) {
        _loadMore();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _startSearch(q.trim());
    });
  }

  Future<void> _startSearch(String q) async {
    if (q.isEmpty) {
      setState(() {
        results = [];
        page = 1;
        hasMore = true;
        currentQuery = '';
      });
      return;
    }

    setState(() {
      loading = true;
      results = [];
      page = 1;
      hasMore = true;
      currentQuery = q;
    });

    final res = await _api.searchMovies(query: q, page: page);
    setState(() {
      results = res;
      loading = false;
      page = 2;
      hasMore = res.length >= 20; // depends on API page size
    });
  }

  Future<void> _loadMore() async {
    if (loading || !hasMore || currentQuery.isEmpty) return;
    setState(() => loading = true);
    final res = await _api.searchMovies(query: currentQuery, page: page);
    setState(() {
      results.addAll(res);
      loading = false;
      page++;
      hasMore = res.isNotEmpty;
    });
  }

  void _openDetail(Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MovieDetailScreen(movie: movie)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final int crossAxisCount = max(2, (screenWidth ~/ 170).toInt());
    const double spacing = 12;
    final usableWidth = max(0, screenWidth - 16);
    final double itemWidth =
        (usableWidth - (crossAxisCount - 1) * spacing) / crossAxisCount;
    final double posterH = itemWidth * 1.5;
    final double extraH = 72;
    final double cardHeight = posterH + extraH;
    final double childAspectRatio = itemWidth / cardHeight;

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          onChanged: _onSearchChanged,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search movies...',
            border: InputBorder.none,
          ),
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _controller.clear();
              _onSearchChanged('');
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            if (currentQuery.isEmpty)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Enter a movie name to search'),
              ),
            if (currentQuery.isNotEmpty && loading && results.isEmpty)
              const Center(child: CircularProgressIndicator()),
            if (results.isNotEmpty)
              Expanded(
                child: GridView.builder(
                  controller: _scrollController,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: spacing,
                    mainAxisSpacing: spacing,
                    childAspectRatio: childAspectRatio,
                  ),
                  itemCount: results.length + (hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == results.length) {
                      // loading indicator at bottom
                      return const Center(child: CircularProgressIndicator());
                    }
                    final movie = results[index];
                    return GestureDetector(
                      onTap: () => _openDetail(movie),
                      child: _ResultCard(movie: movie),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final Movie movie;
  const _ResultCard({required this.movie});

  String _imagePath() {
    if (movie.posterPath.isNotEmpty) return movie.posterPath;
    if (movie.backDropPath.isNotEmpty) return movie.backDropPath;
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final path = _imagePath();
    final imageUrl = path.isNotEmpty
        ? "https://image.tmdb.org/t/p/w500/$path"
        : null;
    final int score = (movie.voteAverage * 10).round();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.08),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: 2 / 3,
                  child: imageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (c, s) =>
                              Container(color: Colors.grey.shade200),
                          errorWidget: (c, s, e) =>
                              Container(color: Colors.grey.shade200),
                        )
                      : Container(
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: Icon(Icons.image_not_supported),
                          ),
                        ),
                ),
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Text(
                      "$score%",
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title.isNotEmpty ? movie.title : 'Unknown',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(
                  movie.releaseDate,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
