// (thay thế file home_screen.dart hiện tại bằng file này)
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:moive_api/model/model.dart';
import 'package:moive_api/screen/see_all.dart';
import 'package:moive_api/services/service.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'movie_detail_screen.dart';
import 'search_screen.dart'; // <-- import màn hình tìm kiếm

enum MovieSection { home, nowShowing, upcoming, popular }

class HomeScreen extends StatefulWidget {
  final String sessionId;
  const HomeScreen({super.key, required this.sessionId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  MovieSection _currentSection = MovieSection.home;

  final APIservices _api = APIservices();

  late Future<List<Movie>> nowShowing;
  List<Movie> upcomingList = [];
  List<Movie> popularList = [];

  int _upcomingPage = 1;
  int _popularPage = 1;

  bool _loadingUpcoming = false;
  bool _loadingPopular = false;

  @override
  void initState() {
    super.initState();
    nowShowing = _api.getNowShowing();
    _loadUpcoming();
    _loadPopular();
  }

  // ================= API LOAD =================

  Future<void> _loadUpcoming() async {
    if (_loadingUpcoming) return;
    _loadingUpcoming = true;
    final data = await _api.getUpComing(page: _upcomingPage);
    setState(() {
      upcomingList.addAll(data);
      _upcomingPage++;
    });
    _loadingUpcoming = false;
  }

  Future<void> _loadPopular() async {
    if (_loadingPopular) return;
    _loadingPopular = true;
    final data = await _api.getPopular(page: _popularPage);
    setState(() {
      popularList.addAll(data);
      _popularPage++;
    });
    _loadingPopular = false;
  }

  // ================= NAV =================

  void _openDetail(Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MovieDetailScreen(movie: movie)),
    );
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(sessionId: widget.sessionId),
      ),
    );
  }

  void _openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    );
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  String get _title {
    switch (_currentSection) {
      case MovieSection.home:
        return "Home";
      case MovieSection.nowShowing:
        return "Now Showing";
      case MovieSection.upcoming:
        return "Upcoming Movies";
      case MovieSection.popular:
        return "Popular Movies";
    }
  }

  // ================= UI helpers =================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Colors.black, Colors.blueGrey],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            "🎬 Movie TMDB",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Khám phá phim đang chiếu, sắp ra mắt và phổ biến nhất từ TMDB",
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Column(
        children: const [
          Divider(thickness: 1),
          SizedBox(height: 10),
          Text("Powered by TMDB API", style: TextStyle(color: Colors.grey)),
          SizedBox(height: 6),
          Text("Developed by You ❤️", style: TextStyle(color: Colors.grey)),
          SizedBox(height: 6),
          Text("Version 1.0.0", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _openSearch,
            tooltip: 'Search movies',
          ),
        ],
      ),

      drawer: Drawer(
        child: Column(
          children: [
            GestureDetector(
              onTap: _openProfile,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: Colors.black,
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.person, color: Colors.white, size: 30),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "View Profile",
                            style: TextStyle(color: Colors.white, fontSize: 18),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.sessionId,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.white70),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            ListTile(
              leading: const Icon(Icons.account_circle),
              title: const Text("Profile"),
              onTap: () {
                Navigator.pop(context);
                _openProfile();
              },
            ),

            _drawerItem(Icons.home, "Home", MovieSection.home),
            _drawerItem(Icons.movie, "Now Showing", MovieSection.nowShowing),
            _drawerItem(Icons.upcoming, "Upcoming", MovieSection.upcoming),
            _drawerItem(Icons.star, "Popular", MovieSection.popular),

            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: _logout,
            ),
          ],
        ),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),

              if (_currentSection == MovieSection.home ||
                  _currentSection == MovieSection.nowShowing)
                _buildNowShowing(),

              if (_currentSection == MovieSection.home ||
                  _currentSection == MovieSection.upcoming)
                _buildHorizontalSection(
                  title: "Upcoming Movies",
                  movies: upcomingList,
                  section: MovieSection.upcoming,
                  onLoadMore: _loadUpcoming,
                ),

              if (_currentSection == MovieSection.home ||
                  _currentSection == MovieSection.popular)
                _buildHorizontalSection(
                  title: "Popular Movies",
                  movies: popularList,
                  section: MovieSection.popular,
                  onLoadMore: _loadPopular,
                ),

              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // ================= WIDGETS =================

  Widget _drawerItem(IconData icon, String title, MovieSection section) {
    final selected = _currentSection == section;
    return ListTile(
      leading: Icon(icon, color: selected ? Colors.blue : null),
      title: Text(
        title,
        style: TextStyle(
          color: selected ? Colors.blue : null,
          fontWeight: selected ? FontWeight.bold : null,
        ),
      ),
      selected: selected,
      onTap: () {
        setState(() => _currentSection = section);
        Navigator.pop(context);
      },
    );
  }

  Widget _buildNowShowing() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Now Showing", style: TextStyle(fontSize: 18)),
        const SizedBox(height: 10),
        FutureBuilder<List<Movie>>(
          future: nowShowing,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final movies = snapshot.data!;
            return CarouselSlider.builder(
              itemCount: movies.length,
              itemBuilder: (_, index, __) {
                final movie = movies[index];
                return GestureDetector(
                  onTap: () => _openDetail(movie),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CachedNetworkImage(
                      imageUrl:
                          "https://image.tmdb.org/t/p/original/${movie.backDropPath}",
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
              options: CarouselOptions(
                autoPlay: true,
                enlargeCenterPage: true,
                aspectRatio: 1.7,
              ),
            );
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildHorizontalSection({
    required String title,
    required List<Movie> movies,
    required VoidCallback onLoadMore,
    required MovieSection section,
  }) {
    final bool isHomePreview = _currentSection == MovieSection.home;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontSize: 18)),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SeeAllScreen(
                      type: title.contains("Upcoming")
                          ? SeeAllType.upcoming
                          : SeeAllType.popular,
                    ),
                  ),
                );
              },
              child: const Text("See all"),
            ),
          ],
        ),

        const SizedBox(height: 8),

        if (isHomePreview) ...[
          Builder(
            builder: (context) {
              final previewCount = min(movies.length, 999);
              if (previewCount == 0) return const SizedBox.shrink();

              final double screenWidth = MediaQuery.of(context).size.width;
              const double paddingSides = 16;
              const double spacing = 12;
              final usableWidth = max(0, screenWidth - paddingSides);
              final int crossAxisCount = max(2, (usableWidth ~/ 170).toInt());
              final double itemWidth =
                  (usableWidth - (crossAxisCount - 1) * spacing) /
                  crossAxisCount;
              final double posterH = itemWidth * 1.5;
              final double extraH = 72;
              final double cardHeight = posterH + extraH;
              final double childAspectRatio = itemWidth / cardHeight;

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: previewCount,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: spacing,
                  childAspectRatio: childAspectRatio,
                ),
                itemBuilder: (context, index) {
                  final movie = movies[index];
                  return MovieCard(
                    movie: movie,
                    onTap: () => _openDetail(movie),
                  );
                },
              );
            },
          ),
        ] else ...[
          SizedBox(
            height: 320,
            child: NotificationListener<ScrollNotification>(
              onNotification: (scroll) {
                if (scroll.metrics.pixels >=
                    scroll.metrics.maxScrollExtent - 200) {
                  onLoadMore();
                }
                return false;
              },
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                primary: false,
                physics: const BouncingScrollPhysics(),
                shrinkWrap: false,
                itemCount: movies.length,
                itemBuilder: (_, index) {
                  final movie = movies[index];
                  return SizedBox(
                    width: 170,
                    child: MovieCard(
                      movie: movie,
                      onTap: () => _openDetail(movie),
                    ),
                  );
                },
              ),
            ),
          ),
        ],

        const SizedBox(height: 20),
      ],
    );
  }
}

/// MovieCard: white rounded card with poster, circular rating badge, title and date
class MovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;

  const MovieCard({Key? key, required this.movie, required this.onTap})
    : super(key: key);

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

    return GestureDetector(
      onTap: onTap,
      child: Container(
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
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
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
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(6.0),
                        child: Icon(
                          Icons.more_horiz,
                          color: Colors.white,
                          size: 16,
                        ),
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
      ),
    );
  }
}
