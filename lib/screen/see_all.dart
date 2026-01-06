import 'package:flutter/material.dart';
import 'package:moive_api/model/model.dart';
import 'package:moive_api/services/service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'movie_detail_screen.dart';

enum SeeAllType { upcoming, popular }

class SeeAllScreen extends StatefulWidget {
  final SeeAllType type;

  const SeeAllScreen({super.key, required this.type});

  @override
  State<SeeAllScreen> createState() => _SeeAllScreenState();
}

class _SeeAllScreenState extends State<SeeAllScreen> {
  final APIservices _api = APIservices();

  List<Movie> movies = [];
  int _page = 1;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading) return;
    _loading = true;

    final data = widget.type == SeeAllType.upcoming
        ? await _api.getUpComing(page: _page)
        : await _api.getPopular(page: _page);

    setState(() {
      movies.addAll(data);
      _page++;
    });

    _loading = false;
  }

  String get _title =>
      widget.type == SeeAllType.upcoming ? "Upcoming Movies" : "Popular Movies";

  void _openDetail(Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MovieDetailScreen(movie: movie)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_title), centerTitle: true),

      body: NotificationListener<ScrollNotification>(
        onNotification: (scroll) {
          if (scroll.metrics.pixels >= scroll.metrics.maxScrollExtent - 300) {
            _loadMore();
          }
          return false;
        },

        child: GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.65,
          ),
          itemCount: movies.length,
          itemBuilder: (_, index) {
            final movie = movies[index];
            return GestureDetector(
              onTap: () => _openDetail(movie),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: CachedNetworkImage(
                  imageUrl:
                      "https://image.tmdb.org/t/p/w500/${movie.posterPath}",
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(color: Colors.grey[300]),
                  errorWidget: (_, __, ___) => const Icon(Icons.error),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
