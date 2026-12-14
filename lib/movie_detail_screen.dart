import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_state.dart';
import 'movie_model.dart';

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

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;
    final kpRating = movie.kinopoiskRating ?? (movie.rating - 0.2);

    return Scaffold(
      appBar: AppBar(
        title: Text(movie.title),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final inWatchlist = appState.isInWatchlist(movie.id);
          final isWatched = appState.isWatched(movie.id);

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 230,
                  width: double.infinity,
                  color: const Color.fromRGBO(255, 82, 82, 0.22),
                  child: movie.posterUrl != null
                      ? Image.network(
                    movie.posterUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(Icons.movie,
                          size: 80, color: Colors.redAccent),
                    ),
                  )
                      : const Center(
                    child: Icon(Icons.movie,
                        size: 80, color: Colors.redAccent),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movie.title,
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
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
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color.fromRGBO(255, 87, 34, 0.18),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'КП ${kpRating.toStringAsFixed(1)}',
                              style: const TextStyle(
                                  color: Colors.deepOrangeAccent,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13),
                            ),
                          ),
                        ],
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
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                appState.toggleWatchlist(movie);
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
                                inWatchlist ? 'Ցանկում է' : 'Դիտել հետո',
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
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                appState.toggleWatched(movie);
                                _showSnackBar(
                                  isWatched
                                      ? 'Հեռացվեց դիտվածներից'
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
                      const SizedBox(height: 28),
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
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  HapticFeedback.mediumImpact();
                                  appState.saveReviewAndRating(
                                    movie: movie,
                                    rating: _selectedRating,
                                    review: _reviewController.text,
                                  );
                                  FocusScope.of(context).unfocus();
                                  _showSnackBar(
                                      'Գնահատականն ու կարծիքը պահպանվեցին ✓');
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.redAccent,
                                  foregroundColor: Colors.white,
                                  padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text('Պահպանել կարծիքը'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}