import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class MovieTrailer extends StatefulWidget {
  final String trailerKey;

  const MovieTrailer({super.key, required this.trailerKey});

  @override
  State<MovieTrailer> createState() => _MovieTrailerState();
}

class _MovieTrailerState extends State<MovieTrailer> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.trailerKey,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showFullscreenButton: true,
        showControls: true,
        mute: false,
        playsInline: false,
      ),
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Trailer', style: TextStyle(color: Colors.white)),
      ),
      body: YoutubePlayerScaffold(
        controller: _controller,
        backgroundColor: Colors.black,
        builder: (context, player) {
          return Center(
            child: AspectRatio(aspectRatio: 16 / 9, child: player),
          );
        },
      ),
    );
  }
}
