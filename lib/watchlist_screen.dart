import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_state.dart';
import 'movie_detail_screen.dart';
import 'movie_model.dart';
import 'poster_widgets.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  Future<void> _removeMovie(Movie movie, int index, {bool showUndo = true}) async {
    HapticFeedback.mediumImpact();
    await appState.removeFromWatchlist(movie.id);

    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF242424),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(
          '«${movie.title}» ֆիլմը հեռացվեց ցանկից',
          style: const TextStyle(color: Colors.white),
        ),
        action: showUndo
            ? SnackBarAction(
          label: 'Ետ բերել',
          textColor: Colors.redAccent,
          onPressed: () {
            HapticFeedback.lightImpact();
            appState.restoreToWatchlist(index, movie);
          },
        )
            : null,
      ),
    );
  }

  Future<void> _confirmAndDeleteMovie(Movie movie, int index) async {
    HapticFeedback.lightImpact();

    final bool? confirmed = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'ConfirmDelete',
      barrierColor: const Color.fromRGBO(0, 0, 0, 0.6),
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Material(
                  color: const Color.fromRGBO(30, 30, 30, 0.85),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(
                      color: Color.fromRGBO(255, 255, 255, 0.14),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            color: Color.fromRGBO(255, 82, 82, 0.16),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.redAccent,
                            size: 30,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Հաստատել ջնջումը',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Վստա՞հ եք, որ ուզում եք ջնջել «${movie.title}» ֆիլմը ցանկից։',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: TextButton(
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  Navigator.of(dialogContext).pop(false);
                                },
                                child: const Text(
                                  'Չեղարկել',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.redAccent,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(true),
                                child: const Text('Ջնջել'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );

    if (confirmed == true && mounted) {
      _removeMovie(movie, index, showUndo: false);
    }
  }

  Future<void> _confirmClearAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Մաքրել ամբողջ ցանկը'),
        content: const Text('Վստա՞հ եք, որ ուզում եք դատարկել դիտելու ցանկը։'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Չեղարկել',
                style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child:
            const Text('Մաքրել', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await appState.clearWatchlist();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final movies = appState.watchlist;

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: const Text('Դիտելու ցանկ'),
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              if (movies.isNotEmpty)
                IconButton(
                  tooltip: 'Մաքրել ցանկը',
                  icon: const Icon(Icons.delete_sweep_outlined,
                      color: Colors.white70),
                  onPressed: _confirmClearAll,
                ),
            ],
            flexibleSpace: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  color: const Color.fromRGBO(18, 18, 18, 0.55),
                ),
              ),
            ),
          ),
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1F1215),
                  Color(0xFF121212),
                  Color(0xFF10151C),
                ],
              ),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: movies.isEmpty
                  ? Center(
                key: const ValueKey('empty_watchlist'),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28, vertical: 36),
                        decoration: BoxDecoration(
                          color:
                          const Color.fromRGBO(255, 255, 255, 0.05),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color:
                            const Color.fromRGBO(255, 255, 255, 0.12),
                          ),
                        ),
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.movie_filter_outlined,
                              size: 84,
                              color: Color.fromRGBO(255, 82, 82, 0.85),
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Ցանկը դատարկ է',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Գլխավոր էջից սեղմեք ֆիլմերի կողքի պահպանման նշանին՝ ցանկը լցնելու համար',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white60,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              )
                  : ListView.builder(
                key: const ValueKey('filled_watchlist'),
                itemCount: movies.length,
                padding: const EdgeInsets.fromLTRB(16, 104, 16, 104),
                itemBuilder: (context, index) {
                  final movie = movies[index];

                  return Dismissible(
                    key: ValueKey(movie.id),
                    direction: DismissDirection.endToStart,
                    movementDuration: const Duration(milliseconds: 220),
                    resizeDuration: const Duration(milliseconds: 260),
                    background: Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      alignment: Alignment.centerRight,
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(255, 82, 82, 0.85),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Icon(Icons.delete_sweep_rounded,
                              color: Colors.white, size: 26),
                          SizedBox(width: 6),
                          Text(
                            'Հեռացնել',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    onDismissed: (_) =>
                        _removeMovie(movie, index, showUndo: true),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: BackdropFilter(
                          filter:
                          ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color.fromRGBO(
                                  255, 255, 255, 0.06),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color.fromRGBO(
                                    255, 255, 255, 0.13),
                              ),
                            ),
                            child: ListTile(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        MovieDetailScreen(movie: movie),
                                  ),
                                );
                              },
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              leading: SizedBox(
                                width: 48,
                                height: 66,
                                child: MoviePosterView(
                                  movie: movie,
                                  borderRadius: 10,
                                  compact: true,
                                ),
                              ),
                              title: Text(
                                movie.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '${movie.genre} • ${movie.year} • ★ ${movie.rating.toStringAsFixed(1)}',
                                  style: const TextStyle(
                                    color: Colors.white60,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.redAccent),
                                onPressed: () =>
                                    _confirmAndDeleteMovie(movie, index),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}