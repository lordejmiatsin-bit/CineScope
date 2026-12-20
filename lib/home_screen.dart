import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'admin_panel_screen.dart';
import 'app_state.dart';
import 'movie_detail_screen.dart';
import 'movie_model.dart';
import 'poster_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String _allGenres = 'Բոլորը';
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: appState.searchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _genres {
    return [_allGenres, ...appState.movies.map((m) => m.genre).toSet()];
  }

  List<Movie> get _filteredMovies {
    final query = appState.searchQuery.trim().toLowerCase();
    final selectedGenre = appState.selectedGenre;

    final list = appState.movies.where((movie) {
      final matchesTitle = movie.title.toLowerCase().contains(query);
      final matchesDirector = movie.director.toLowerCase().contains(query);
      final matchesActor =
      movie.cast.any((c) => c.name.toLowerCase().contains(query));
      final matchesQuery =
          query.isEmpty || matchesTitle || matchesDirector || matchesActor;

      final matchesGenre =
          selectedGenre == _allGenres || movie.genre == selectedGenre;
      return matchesQuery && matchesGenre;
    }).toList();

    switch (appState.sortMode) {
      case MovieSortMode.highestRating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case MovieSortMode.newestYear:
        list.sort((a, b) => b.year.compareTo(a.year));
        break;
      case MovieSortMode.alphabetical:
        list.sort((a, b) => a.title.compareTo(b.title));
        break;
      case MovieSortMode.defaultOrder:
        break;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final genres = _genres;
        if (!genres.contains(appState.selectedGenre)) {
          appState.selectedGenre = _allGenres;
        }
        final movies = _filteredMovies;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'CineScope 🎬',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              if (appState.isAdmin)
                IconButton(
                  tooltip: 'Ադմին Պանել',
                  icon: const Icon(Icons.admin_panel_settings_rounded,
                      color: Colors.redAccent),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AdminPanelScreen()),
                    );
                  },
                ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: appState.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Որոնել ֆիլմ, դերասան կամ ռեժիսոր...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Colors.redAccent,
                    ),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey),
                      onPressed: () {
                        _searchController.clear();
                        appState.setSearchQuery('');
                      },
                    ),
                    filled: true,
                    fillColor: const Color(0xFF1E1E1E),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: genres.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final genre = genres[index];
                      final isSelected = genre == appState.selectedGenre;

                      return ChoiceChip(
                        label: Text(genre),
                        selected: isSelected,
                        showCheckmark: false,
                        selectedColor: Colors.redAccent,
                        backgroundColor: const Color(0xFF1E1E1E),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey,
                        ),
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          appState.setSelectedGenre(genre);
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Ֆիլմեր (${movies.length})',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    DropdownButton<MovieSortMode>(
                      value: appState.sortMode,
                      dropdownColor: const Color(0xFF1E1E1E),
                      underline: const SizedBox.shrink(),
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13),
                      items: const [
                        DropdownMenuItem(
                          value: MovieSortMode.defaultOrder,
                          child: Text('Հիմնական'),
                        ),
                        DropdownMenuItem(
                          value: MovieSortMode.highestRating,
                          child: Text('Բարձր ռեյտինգ ★'),
                        ),
                        DropdownMenuItem(
                          value: MovieSortMode.newestYear,
                          child: Text('Նորագույն'),
                        ),
                        DropdownMenuItem(
                          value: MovieSortMode.alphabetical,
                          child: Text('Անունով A-Z'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          appState.setSortMode(val);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: movies.isEmpty
                      ? const Center(
                    child: Text(
                      'Ֆիլմեր չեն գտնվել',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                      : GridView.builder(
                    padding: const EdgeInsets.only(bottom: 104),
                    itemCount: movies.length,
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.70,
                    ),
                    itemBuilder: (context, index) {
                      final movie = movies[index];
                      final inWatchlist =
                      appState.isInWatchlist(movie.id);
                      final isWatched = appState.isWatched(movie.id);

                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  MovieDetailScreen(movie: movie),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1E1E),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color.fromRGBO(
                                  255, 255, 255, 0.06),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Stack(
                                  children: [
                                    MoviePosterView(
                                      movie: movie,
                                      borderRadius: 14,
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: GestureDetector(
                                        onTap: () async {
                                          HapticFeedback.lightImpact();
                                          await appState.toggleWatchlist(movie);
                                          if (!mounted) return;
                                          ScaffoldMessenger.of(context)
                                              .clearSnackBars();
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              backgroundColor:
                                              const Color(0xFF242424),
                                              behavior: SnackBarBehavior
                                                  .floating,
                                              margin: const EdgeInsets
                                                  .fromLTRB(
                                                  16, 0, 16, 96),
                                              shape:
                                              RoundedRectangleBorder(
                                                borderRadius:
                                                BorderRadius.circular(
                                                    12),
                                              ),
                                              content: Text(
                                                inWatchlist
                                                    ? '«${movie.title}»-ը հեռացվեց ցանկից'
                                                    : '«${movie.title}»-ը պահպանվեց ցանկում ✓',
                                                style: const TextStyle(
                                                    color: Colors.white),
                                              ),
                                            ),
                                          );
                                        },
                                        child: Container(
                                          padding:
                                          const EdgeInsets.all(6),
                                          decoration: const BoxDecoration(
                                            color: Color.fromRGBO(
                                                0, 0, 0, 0.65),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            inWatchlist
                                                ? Icons.bookmark
                                                : Icons.bookmark_border,
                                            size: 18,
                                            color: inWatchlist
                                                ? Colors.redAccent
                                                : Colors.white70,
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (isWatched)
                                      Positioned(
                                        top: 8,
                                        left: 8,
                                        child: Container(
                                          padding:
                                          const EdgeInsets.all(5),
                                          decoration: const BoxDecoration(
                                            color: Color.fromRGBO(
                                                0, 0, 0, 0.65),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.check_circle,
                                            size: 16,
                                            color: Colors.greenAccent,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      movie.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            movie.genre,
                                            style: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 12,
                                            ),
                                            maxLines: 1,
                                            overflow:
                                            TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.star,
                                              color: Colors.amber,
                                              size: 14,
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                              movie.rating
                                                  .toStringAsFixed(1),
                                              style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight:
                                                  FontWeight.w600),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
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
            ),
          ),
        );
      },
    );
  }
}