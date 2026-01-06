import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:http/http.dart' as http;
import 'package:moive_api/services/service.dart'; // to reuse apiKey constant
import '../model/model.dart';
import '../trailer/movietrailer.dart';
import '../services/trailer_service.dart';

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen>
    with SingleTickerProviderStateMixin {
  List<_Cast> _cast = [];
  bool _loadingCast = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _fetchCredits();
    _tabController = TabController(length: 3, vsync: this);
  }

  Future<void> _fetchCredits() async {
    try {
      final id = widget.movie.id;
      final uri = Uri.parse(
        'https://api.themoviedb.org/3/movie/$id/credits?api_key=$apiKey&language=en-US',
      );
      final resp = await http.get(uri);
      if (resp.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(resp.body);
        final List<dynamic> castList = body['cast'] ?? [];
        setState(() {
          _cast = castList
              .map((e) => _Cast.fromMap(e as Map<String, dynamic>))
              .toList();
          _loadingCast = false;
        });
      } else {
        setState(() {
          _cast = [];
          _loadingCast = false;
        });
      }
    } catch (_) {
      setState(() {
        _cast = [];
        _loadingCast = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String? _imageUrl(String path, {String size = 'w500'}) {
    if (path.isEmpty) return null;
    return 'https://image.tmdb.org/t/p/$size/$path';
  }

  Widget _ratingBadge(double rating) {
    final percent = (rating * 10).round();
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.greenAccent, width: 3),
      ),
      child: Text(
        '$percent%',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  Future<void> _playTrailer() async {
    final trailerKey = await TrailerService.getYoutubeTrailerKey(
      widget.movie.id,
    );
    if (trailerKey == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Không có trailer')));
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MovieTrailer(trailerKey: trailerKey)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgUrl = widget.movie.backDropPath.isNotEmpty
        ? _imageUrl(widget.movie.backDropPath, size: 'original')
        : null;
    final posterUrl = widget.movie.posterPath.isNotEmpty
        ? _imageUrl(widget.movie.posterPath)
        : null;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background image
          if (bgUrl != null)
            Positioned.fill(child: Image.network(bgUrl, fit: BoxFit.cover)),

          // Blur overlay
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(color: Colors.black.withOpacity(0.6)),
            ),
          ),

          // Content centered, constrained width for large screens
          SafeArea(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),

                      // Top area: poster | main info | right sidebar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final isNarrow = constraints.maxWidth < 800;
                            return isNarrow
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildTopRow(posterUrl, posterWidth: 160),
                                      const SizedBox(height: 18),
                                      _buildTabsArea(),
                                    ],
                                  )
                                : Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Poster
                                      _buildPoster(posterUrl, width: 220),
                                      const SizedBox(width: 20),
                                      // Main info (flexible)
                                      Expanded(child: _buildMainInfo()),
                                      const SizedBox(width: 20),
                                      // Sidebar
                                      SizedBox(
                                        width: 260,
                                        child: _buildSidebar(),
                                      ),
                                    ],
                                  );
                          },
                        ),
                      ),

                      const SizedBox(height: 24),

                      // On narrow screens, show tabs after header
                      Builder(
                        builder: (context) {
                          if (MediaQuery.of(context).size.width < 800) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                              ),
                              child:
                                  _buildSidebar(), // show sidebar below on mobile
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),

                      const SizedBox(height: 28),

                      // Top billed cast
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: const Text(
                          'Top Billed Cast',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 160,
                        child: _loadingCast
                            ? const Center(child: CircularProgressIndicator())
                            : _cast.isEmpty
                            ? const Center(
                                child: Text(
                                  'No cast',
                                  style: TextStyle(color: Colors.white54),
                                ),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                scrollDirection: Axis.horizontal,
                                itemCount: _cast.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 12),
                                itemBuilder: (context, index) {
                                  final c = _cast[index];
                                  return _CastCard(c: c);
                                },
                              ),
                      ),

                      const SizedBox(height: 30),

                      // Overview / full cast & crew / social tabs simplified
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Overview',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.movie.overview.isNotEmpty
                                  ? widget.movie.overview
                                  : 'No overview available.',
                              style: const TextStyle(
                                color: Colors.white70,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 24),
                            // Tabs (Social/Reviews/Discussions) - simplified placeholders
                            Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.white10,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                children: [
                                  TabBar(
                                    controller: _tabController,
                                    labelColor: Colors.white,
                                    unselectedLabelColor: Colors.white70,
                                    indicatorColor: Colors.blueAccent,
                                    tabs: const [
                                      Tab(text: 'Social'),
                                      Tab(text: 'Reviews'),
                                      Tab(text: 'Discussions'),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 220,
                                    child: TabBarView(
                                      controller: _tabController,
                                      children: [
                                        _buildSocialTab(),
                                        _buildReviewsTab(),
                                        _buildDiscussionsTab(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Back button
          Positioned(
            top: 12,
            left: 12,
            child: CircleAvatar(
              backgroundColor: Colors.black54,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopRow(String? posterUrl, {double posterWidth = 160}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPoster(posterUrl, width: posterWidth),
        const SizedBox(width: 16),
        Expanded(child: _buildMainInfo()),
        const SizedBox(width: 16),
        SizedBox(width: 200, child: _buildSidebar()),
      ],
    );
  }

  Widget _buildPoster(String? posterUrl, {double width = 220}) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.6),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
            borderRadius: BorderRadius.circular(16),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: posterUrl != null
                ? CachedNetworkImage(
                    imageUrl: posterUrl,
                    width: width,
                    fit: BoxFit.cover,
                  )
                : Container(
                    width: width,
                    height: width * 1.5,
                    color: Colors.grey[800],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildMainInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title + year + meta
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                '${widget.movie.title} ${widget.movie.releaseDate.isNotEmpty ? '(${_yearFromDate(widget.movie.releaseDate)})' : ''}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(_subTitleText(), style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 12),

        // Rating + buttons
        Row(
          children: [
            _ratingBadge(widget.movie.voteAverage),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: _playTrailer,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Play Trailer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.favorite_border),
              color: Colors.white,
            ),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.bookmark_border),
              color: Colors.white,
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Short tagline / one-liner (we don't have tagline on Movie model — placeholder)
        Text(
          'The world of Pandora will change forever.',
          style: TextStyle(color: Colors.white70, fontStyle: FontStyle.italic),
        ),

        const SizedBox(height: 12),

        // Key people rows (directors, writers) - placeholders since Movie model doesn't have these fields
        Wrap(
          spacing: 18,
          runSpacing: 6,
          children: [
            _metaColumn('Director', ['James Cameron']),
            _metaColumn('Writers', ['James Cameron', 'Rick Jaffa']),
            _metaColumn(
              'Stars',
              _cast.isNotEmpty
                  ? _cast.take(3).map((c) => c.name).toList()
                  : ['—'],
            ),
          ],
        ),
      ],
    );
  }

  Widget _metaColumn(String title, List<String> values) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 220,
          child: Text(
            values.join(', '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildSidebar() {
    // Sidebar details: original title, status, language, budget, revenue, keywords
    // We don't have all these in Movie model — show only available fields and placeholders.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _infoRow('Original Title', widget.movie.title),
        const SizedBox(height: 10),
        _infoRow('Status', 'Released'),
        const SizedBox(height: 10),
        _infoRow('Original Language', 'English'),
        const SizedBox(height: 10),
        _infoRow('Budget', '\$250,000,000'),
        const SizedBox(height: 10),
        _infoRow('Revenue', '\$1,083,093,234'),
        const SizedBox(height: 14),
        const Text(
          'Keywords',
          style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const [
            Chip(label: Text('adventure')),
            Chip(label: Text('action')),
            Chip(label: Text('fantasy')),
          ],
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Text(label, style: const TextStyle(color: Colors.white70)),
        ),
        Expanded(
          flex: 6,
          child: Text(value, style: const TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  String _subTitleText() {
    // Construct a small subtitle line from available data
    final year = widget.movie.releaseDate.isNotEmpty
        ? _yearFromDate(widget.movie.releaseDate)
        : '';
    final duration = '3h 18m'; // placeholder — your API may provide runtime
    final genres =
        'Action, Adventure'; // placeholder — your API may provide genres
    return '$year • $genres • $duration';
  }

  String _yearFromDate(String date) {
    try {
      return DateTime.parse(date).year.toString();
    } catch (_) {
      return '';
    }
  }

  Widget _buildTabsArea() {
    return Column(
      children: [
        // On wide screens this area is already inside the main layout,
        // on narrow we use this method to show trailer/actions & sidebar stacked.
        Row(
          children: [
            _ratingBadge(widget.movie.voteAverage),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: _playTrailer,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Play Trailer'),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.favorite_border),
              color: Colors.white,
            ),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.bookmark_border),
              color: Colors.white,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSocialTab() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: const [
          ListTile(
            leading: CircleAvatar(child: Icon(Icons.person)),
            title: Text('User1'),
            subtitle: Text('Quick comment about the movie...'),
          ),
          Divider(),
          ListTile(
            leading: CircleAvatar(child: Icon(Icons.person)),
            title: Text('User2'),
            subtitle: Text('Another short comment...'),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsTab() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: const [
          ListTile(
            title: Text('Review by Critic A'),
            subtitle: Text('This movie is great because...'),
          ),
          Divider(),
          ListTile(
            title: Text('Review by Critic B'),
            subtitle: Text('Mixed feelings about...'),
          ),
        ],
      ),
    );
  }

  Widget _buildDiscussionsTab() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: const [
          ListTile(
            title: Text('Discussion: Production costs'),
            subtitle: Text('Thread starter: user123'),
          ),
          Divider(),
          ListTile(
            title: Text('Discussion: Spoilers'),
            subtitle: Text('Thread starter: cinephile'),
          ),
        ],
      ),
    );
  }
}

/// Simple Cast model used locally for credits
class _Cast {
  final int id;
  final String name;
  final String character;
  final String profilePath;

  _Cast({
    required this.id,
    required this.name,
    required this.character,
    required this.profilePath,
  });

  factory _Cast.fromMap(Map<String, dynamic> json) {
    return _Cast(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      character: json['character'] ?? '',
      profilePath: json['profile_path'] ?? '',
    );
  }

  String? get imageUrl => profilePath.isNotEmpty
      ? 'https://image.tmdb.org/t/p/w200/$profilePath'
      : null;
}

class _CastCard extends StatelessWidget {
  final _Cast c;
  const _CastCard({required this.c});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: c.imageUrl != null
                ? CachedNetworkImage(
                    imageUrl: c.imageUrl!,
                    width: 90,
                    height: 110,
                    fit: BoxFit.cover,
                    placeholder: (c, s) =>
                        Container(color: Colors.grey.shade200),
                    errorWidget: (c, s, e) =>
                        Container(color: Colors.grey.shade200),
                  )
                : Container(
                    width: 90,
                    height: 110,
                    color: Colors.grey.shade200,
                  ),
          ),
          const SizedBox(height: 6),
          Text(
            c.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 2),
          Text(
            c.character,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
