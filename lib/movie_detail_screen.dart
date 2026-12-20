import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'app_state.dart';
import 'movie_data.dart';
import 'movie_model.dart';
import 'poster_widgets.dart';

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;

  const MovieDetailScreen({
    super.key,
    required this.movie,
  });

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  late final TextEditingController _reviewController;
  late int _selectedRating;

  @override
  void initState() {
    super.initState();
    _reviewController = TextEditingController(
      text: appState.getUserReview(widget.movie.id),
    );
    _selectedRating = appState.getUserRating(widget.movie.id) ?? 8;
    unawaited(appState.loadOtherReviewsForMovie(widget.movie.id));
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF242424),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(message, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Future<void> _openTrailer(Movie movie) async {
    final query = Uri.encodeComponent('${movie.title} ${movie.year} trailer');
    final urlString =
    (movie.trailerUrl != null && movie.trailerUrl!.trim().isNotEmpty)
        ? movie.trailerUrl!.trim()
        : 'https://www.youtube.com/results?search_query=$query';

    final uri = Uri.parse(urlString);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      _showSnackBar('Չհաջողվեց բացել YouTube-ը');
    }
  }

  void _showActorFilmography(CastMember member) {
    final actorMovies = appState.moviesByActor(member.name);
    final bio = actorBios[member.name];

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ActorAvatarView(
                    name: member.name,
                    photoUrl: member.photoUrl,
                    radius: 28,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.name,
                          style: const TextStyle(
                              fontSize: 19, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Դերը՝ ${member.role.isNotEmpty ? member.role : "Դերասան"}',
                          style: const TextStyle(
                              color: Colors.redAccent, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (bio != null) ...[
                const SizedBox(height: 14),
                Text(
                  bio,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 13, height: 1.4),
                ),
              ],
              const SizedBox(height: 18),
              Text(
                'Ֆիլմոգրաֆիա (${actorMovies.length} ֆիլմ)',
                style:
                const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...actorMovies.map((m) {
                final isCurrent = m.id == widget.movie.id;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: SizedBox(
                    width: 40,
                    height: 54,
                    child: MoviePosterView(
                      movie: m,
                      borderRadius: 8,
                      compact: true,
                    ),
                  ),
                  title: Text(
                    m.title,
                    style: TextStyle(
                      fontWeight:
                      isCurrent ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  subtitle: Text(
                    '${m.genre} • ${m.year} • ★ ${m.rating.toStringAsFixed(1)}',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  trailing: isCurrent
                      ? const Text('Բացված է',
                      style: TextStyle(color: Colors.white38, fontSize: 12))
                      : const Icon(Icons.arrow_forward_ios,
                      size: 14, color: Colors.white54),
                  onTap: isCurrent
                      ? null
                      : () {
                    Navigator.pop(sheetCtx);
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MovieDetailScreen(movie: m),
                      ),
                    );
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final movie = appState.movies.firstWhere(
              (m) => m.id == widget.movie.id,
          orElse: () => widget.movie,
        );
        final inWatchlist = appState.isInWatchlist(movie.id);
        final isWatched = appState.isWatched(movie.id);
        final hasSavedReview = appState.getUserReview(movie.id).isNotEmpty;
        final otherReviews = appState.otherReviewsForMovie(movie.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(movie.title),
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              IconButton(
                icon: Icon(
                  inWatchlist ? Icons.bookmark : Icons.bookmark_border,
                  color: inWatchlist ? Colors.redAccent : Colors.white,
                ),
                onPressed: () async {
                  HapticFeedback.lightImpact();
                  await appState.toggleWatchlist(movie);
                  if (!mounted) return;
                  _showSnackBar(
                    inWatchlist
                        ? 'Հեռացվեց դիտելու ցանկից'
                        : 'Ավելացվեց դիտելու ցանկում ✓',
                  );
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 230,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      MoviePosterView(movie: movie, borderRadius: 0),
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Color.fromRGBO(18, 18, 18, 0.9),
                              Color(0xFF121212),
                            ],
                            stops: [0.45, 0.85, 1.0],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movie.title,
                        style: const TextStyle(
                            fontSize: 26, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      if (movie.director.isNotEmpty || movie.duration.isNotEmpty)
                        Text(
                          [
                            if (movie.director.isNotEmpty)
                              'Ռեժիսոր՝ ${movie.director}',
                            if (movie.duration.isNotEmpty) movie.duration,
                          ].join(' • '),
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 13),
                        ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Chip(
                            label: Text('${movie.genre} • ${movie.year}'),
                            backgroundColor: const Color(0xFF1E1E1E),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color.fromRGBO(255, 193, 7, 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star,
                                    color: Colors.amber, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  'IMDb ${movie.rating.toStringAsFixed(1)}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          if (movie.kinopoiskRating != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color.fromRGBO(255, 87, 34, 0.18),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'КП ${movie.kinopoiskRating!.toStringAsFixed(1)}',
                                style: const TextStyle(
                                    color: Colors.deepOrangeAccent,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _openTrailer(movie),
                          icon: const Icon(Icons.play_circle_fill_rounded,
                              color: Colors.redAccent),
                          label: const Text(
                            'Դիտել թրեյլերը YouTube-ում',
                            style: TextStyle(color: Colors.white),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: const BorderSide(
                                color: Color.fromRGBO(255, 82, 82, 0.55)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Նկարագրություն',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        movie.description,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14, height: 1.5),
                      ),
                      if (movie.cast.isNotEmpty) ...[
                        const SizedBox(height: 22),
                        const Text(
                          'Դերասանական կազմ',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 112,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: movie.cast.length,
                            separatorBuilder: (_, __) =>
                            const SizedBox(width: 10),
                            itemBuilder: (context, index) {
                              final member = movie.cast[index];
                              return GestureDetector(
                                onTap: () => _showActorFilmography(member),
                                child: Container(
                                  width: 110,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1E1E1E),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: const Color.fromRGBO(
                                          255, 255, 255, 0.08),
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      ActorAvatarView(
                                        name: member.name,
                                        photoUrl: member.photoUrl,
                                        radius: 22,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        member.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        member.role,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.white54,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                HapticFeedback.lightImpact();
                                await appState.toggleWatchlist(movie);
                                if (!mounted) return;
                                _showSnackBar(
                                  inWatchlist
                                      ? 'Հեռացվեց դիտելու ցանկից'
                                      : 'Ավելացվեց դիտելու ցանկում ✓',
                                );
                              },
                              icon: Icon(inWatchlist
                                  ? Icons.bookmark_added
                                  : Icons.bookmark_add),
                              label: Text(
                                inWatchlist ? 'Ցանկում է' : 'Պահել հետո',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: inWatchlist
                                    ? const Color(0xFF2A2A2A)
                                    : Colors.redAccent,
                                foregroundColor: Colors.white,
                                padding:
                                const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                HapticFeedback.lightImpact();
                                await appState.toggleWatched(movie);
                                if (!mounted) return;
                                _showSnackBar(
                                  isWatched
                                      ? 'Նշվեց որպես չդիտված'
                                      : 'Նշվեց որպես դիտված ✓',
                                );
                              },
                              icon: Icon(
                                isWatched
                                    ? Icons.check_circle
                                    : Icons.visibility_outlined,
                                color: isWatched
                                    ? Colors.greenAccent
                                    : Colors.white70,
                              ),
                              label: Text(
                                isWatched ? 'Դիտված է' : 'Նշել դիտված',
                                style: TextStyle(
                                  color: isWatched
                                      ? Colors.greenAccent
                                      : Colors.white,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: isWatched
                                      ? Colors.greenAccent
                                      : Colors.white24,
                                ),
                                padding:
                                const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E1E),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Իմ գնահատականը',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '$_selectedRating / 10 ★',
                                  style: const TextStyle(
                                    color: Colors.amber,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Slider(
                              value: _selectedRating.toDouble(),
                              min: 1,
                              max: 10,
                              divisions: 9,
                              activeColor: Colors.redAccent,
                              inactiveColor: Colors.white24,
                              onChanged: (val) {
                                setState(() {
                                  _selectedRating = val.round();
                                });
                              },
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _reviewController,
                              maxLines: 3,
                              decoration: InputDecoration(
                                hintText: 'Գրեք ձեր կարծիքը ֆիլմի մասին...',
                                filled: true,
                                fillColor: const Color(0xFF141414),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      HapticFeedback.mediumImpact();
                                      await appState.saveReviewAndRating(
                                        movie: movie,
                                        rating: _selectedRating,
                                        review: _reviewController.text,
                                      );
                                      if (!mounted) return;
                                      FocusScope.of(context).unfocus();
                                      _showSnackBar('Գնահատականն ու կարծիքը պահպանվեցին ✓');
                                      await appState.loadOtherReviewsForMovie(movie.id);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.redAccent,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    child: const Text('Պահպանել'),
                                  ),
                                ),
                                if (hasSavedReview) ...[
                                  const SizedBox(width: 10),
                                  IconButton(
                                    tooltip: 'Ջնջել կարծիքը',
                                    icon: const Icon(Icons.delete_outline,
                                        color: Colors.redAccent),
                                    onPressed: () async {
                                      _reviewController.clear();
                                      await appState.deleteReview(movie.id);
                                      if (!mounted) return;
                                      _showSnackBar('Կարծիքը ջնջվեց');
                                      await appState.loadOtherReviewsForMovie(movie.id);
                                    },
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (otherReviews.isNotEmpty) ...[
                        const SizedBox(height: 22),
                        const Text(
                          'Այլ օգտատերերի կարծիքները',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        ...otherReviews.map((entry) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A1A1A),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color.fromRGBO(
                                  255, 255, 255, 0.08),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    entry.authorName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  if (entry.rating > 0)
                                    Text(
                                      '${entry.rating} / 10 ★',
                                      style: const TextStyle(
                                          color: Colors.amber,
                                          fontSize: 12),
                                    ),
                                ],
                              ),
                              if (entry.review.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  entry.review,
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 13),
                                ),
                              ],
                            ],
                          ),
                        )),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
