import 'package:flutter/material.dart';
import 'movie_data.dart';
import 'movie_model.dart';

enum MovieSortMode { defaultOrder, highestRating, newestYear, alphabetical }

class UserAccount {
  String name;
  final String login;
  final String password;
  final bool isAdmin;

  UserAccount({
    required this.name,
    required this.login,
    required this.password,
    this.isAdmin = false,
  });
}

class MovieReviewEntry {
  final String authorName;
  final String authorLogin;
  final int rating;
  final String review;

  const MovieReviewEntry({
    required this.authorName,
    required this.authorLogin,
    required this.rating,
    required this.review,
  });
}

class _UserData {
  final List<Movie> watchlist = [];
  final Set<int> watchedIds = {};
  final Map<int, int> userRatings = {};
  final Map<int, String> userReviews = {};
  bool autoRemoveFromWatchlist = true;
}

class AppState extends ChangeNotifier {
  final List<Movie> movies = List<Movie>.from(movieList);

  final List<UserAccount> _accounts = [
    UserAccount(
      name: 'Ադմինիստրատոր',
      login: 'admin',
      password: 'admin123',
      isAdmin: true,
    ),
    UserAccount(
      name: 'Իշխան',
      login: 'user',
      password: '1234',
      isAdmin: false,
    ),
  ];

  final Map<String, _UserData> _userDataByLogin = {};

  bool isLoggedIn = false;
  bool isAdmin = false;
  String _currentLoginKey = 'guest';
  String userName = 'Հյուր';

  // Home screen-ի ֆիլտրերի վիճակը (որ թերթելիս չկորչի)
  String searchQuery = '';
  String selectedGenre = 'Բոլորը';
  MovieSortMode sortMode = MovieSortMode.defaultOrder;

  _UserData get _currentData {
    return _userDataByLogin.putIfAbsent(_currentLoginKey, () => _UserData());
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  void setSelectedGenre(String genre) {
    selectedGenre = genre;
    notifyListeners();
  }

  void setSortMode(MovieSortMode mode) {
    sortMode = mode;
    notifyListeners();
  }

  // === EMIL (DB): Մուտք և Գրանցում (users աղյուսակ, SHA-256) ===

  String? login(String loginInput, String passwordInput) {
    final cleanLogin = loginInput.trim().toLowerCase();
    final cleanPass = passwordInput.trim();

    if (cleanLogin.isEmpty || cleanPass.isEmpty) {
      return 'Խնդրում ենք լրացնել բոլոր դաշտերը';
    }

    for (final acc in _accounts) {
      if (acc.login.toLowerCase() == cleanLogin && acc.password == cleanPass) {
        isLoggedIn = true;
        isAdmin = acc.isAdmin;
        _currentLoginKey = acc.login.toLowerCase();
        userName = acc.name;
        notifyListeners();
        return null;
      }
    }
    return 'Սխալ մուտքանուն կամ գաղտնաբառ';
  }

  String? register({
    required String name,
    required String email,
    required String password,
  }) {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanPass = password.trim();

    if (cleanName.length < 2) {
      return 'Անունը պետք է լինի առնվազն 2 տառ';
    }
    if (cleanEmail.isEmpty) {
      return 'Մուտքագրեք մուտքանուն կամ էլ. փոստ';
    }
    if (cleanPass.length < 4) {
      return 'Գաղտնաբառը պետք է լինի առնվազն 4 նիշ';
    }
    if (_accounts.any((a) => a.login.toLowerCase() == cleanEmail)) {
      return 'Այս մուտքանունը արդեն զբաղված է';
    }

    final newAcc = UserAccount(
      name: cleanName,
      login: cleanEmail,
      password: cleanPass,
      isAdmin: false,
    );
    _accounts.add(newAcc);
    isLoggedIn = true;
    isAdmin = false;
    _currentLoginKey = cleanEmail;
    userName = cleanName;
    notifyListeners();
    return null;
  }

  void loginAsGuest() {
    isLoggedIn = true;
    isAdmin = false;
    _currentLoginKey = 'guest';
    userName = 'Հյուր';
    notifyListeners();
  }

  void logout() {
    isLoggedIn = false;
    isAdmin = false;
    notifyListeners();
  }

  void updateUserName(String newName) {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    userName = trimmed;
    for (final acc in _accounts) {
      if (acc.login.toLowerCase() == _currentLoginKey) {
        acc.name = trimmed;
      }
    }
    notifyListeners();
  }

  // === EMIL (DB): Ֆիլմերի CRUD (movies աղյուսակ) ===

  void addMovie({
    required String title,
    required String genre,
    required int year,
    required double rating,
    required String description,
    String director = '',
    String duration = '',
    String? posterUrl,
    String? trailerUrl,
    List<CastMember> cast = const [],
  }) {
    final nextId = movies.isEmpty
        ? 1
        : movies.map((m) => m.id).reduce((a, b) => a > b ? a : b) + 1;

    final newMovie = Movie(
      id: nextId,
      title: title.trim(),
      genre: genre.trim(),
      year: year,
      rating: rating,
      kinopoiskRating: rating,
      description: description.trim(),
      director: director.trim(),
      duration: duration.trim(),
      posterUrl: (posterUrl != null && posterUrl.trim().isNotEmpty)
          ? posterUrl.trim()
          : null,
      trailerUrl: (trailerUrl != null && trailerUrl.trim().isNotEmpty)
          ? trailerUrl.trim()
          : null,
      cast: cast,
    );

    movies.insert(0, newMovie);
    notifyListeners();
  }

  void updateMovie(Movie updated) {
    final idx = movies.indexWhere((m) => m.id == updated.id);
    if (idx != -1) {
      movies[idx] = updated;
      for (final data in _userDataByLogin.values) {
        final wIdx = data.watchlist.indexWhere((m) => m.id == updated.id);
        if (wIdx != -1) {
          data.watchlist[wIdx] = updated;
        }
      }
      notifyListeners();
    }
  }

  void deleteMovie(int movieId) {
    movies.removeWhere((m) => m.id == movieId);
    for (final data in _userDataByLogin.values) {
      data.watchlist.removeWhere((m) => m.id == movieId);
      data.watchedIds.remove(movieId);
      data.userRatings.remove(movieId);
      data.userReviews.remove(movieId);
    }
    notifyListeners();
  }

  // === EMIL (DB): Watchlist, Դիտված և Կարծիքներ ===

  List<Movie> get watchlist => _currentData.watchlist;

  bool isInWatchlist(int movieId) {
    return _currentData.watchlist.any((m) => m.id == movieId);
  }

  void toggleWatchlist(Movie movie) {
    if (isInWatchlist(movie.id)) {
      _currentData.watchlist.removeWhere((m) => m.id == movie.id);
    } else {
      _currentData.watchlist.add(movie);
    }
    notifyListeners();
  }

  void removeFromWatchlist(int movieId) {
    _currentData.watchlist.removeWhere((m) => m.id == movieId);
    notifyListeners();
  }

  void restoreToWatchlist(int index, Movie movie) {
    if (isInWatchlist(movie.id)) return;
    final list = _currentData.watchlist;
    final safeIndex = index <= list.length ? index : list.length;
    list.insert(safeIndex, movie);
    notifyListeners();
  }

  void clearWatchlist() {
    _currentData.watchlist.clear();
    notifyListeners();
  }

  bool isWatched(int movieId) => _currentData.watchedIds.contains(movieId);

  void toggleWatched(Movie movie) {
    if (_currentData.watchedIds.contains(movie.id)) {
      _currentData.watchedIds.remove(movie.id);
    } else {
      _currentData.watchedIds.add(movie.id);
      if (_currentData.autoRemoveFromWatchlist) {
        _currentData.watchlist.removeWhere((m) => m.id == movie.id);
      }
    }
    notifyListeners();
  }

  int? getUserRating(int movieId) => _currentData.userRatings[movieId];

  String getUserReview(int movieId) => _currentData.userReviews[movieId] ?? '';

  void saveReviewAndRating({
    required Movie movie,
    required int rating,
    required String review,
  }) {
    _currentData.watchedIds.add(movie.id);
    _currentData.userRatings[movie.id] = rating;
    if (review.trim().isNotEmpty) {
      _currentData.userReviews[movie.id] = review.trim();
    } else {
      _currentData.userReviews.remove(movie.id);
    }
    if (_currentData.autoRemoveFromWatchlist) {
      _currentData.watchlist.removeWhere((m) => m.id == movie.id);
    }
    notifyListeners();
  }

  void deleteReview(int movieId) {
    _currentData.userReviews.remove(movieId);
    notifyListeners();
  }

  bool get autoRemoveFromWatchlist => _currentData.autoRemoveFromWatchlist;

  void setAutoRemoveFromWatchlist(bool value) {
    _currentData.autoRemoveFromWatchlist = value;
    notifyListeners();
  }

  // Մյուս իրական օգտատերերի կարծիքները տվյալ ֆիլմի համար
  List<MovieReviewEntry> otherReviewsForMovie(int movieId) {
    final result = <MovieReviewEntry>[];
    for (final entry in _userDataByLogin.entries) {
      if (entry.key == _currentLoginKey) continue;
      final data = entry.value;
      final rating = data.userRatings[movieId];
      final review = data.userReviews[movieId] ?? '';
      if (rating != null || review.isNotEmpty) {
        String authorName = entry.key;
        for (final acc in _accounts) {
          if (acc.login.toLowerCase() == entry.key) {
            authorName = acc.name;
            break;
          }
        }
        result.add(MovieReviewEntry(
          authorName: authorName,
          authorLogin: entry.key,
          rating: rating ?? 0,
          review: review,
        ));
      }
    }
    return result;
  }

  // --- Վիճակագրություն Պրոֆիլի և Ադմինի համար ---

  List<Movie> get watchedMovies {
    return movies
        .where((m) => _currentData.watchedIds.contains(m.id))
        .toList();
  }

  int get watchedCount => watchedMovies.length;

  int get watchlistCount => _currentData.watchlist.length;

  String get averageRating {
    final ratings = _currentData.userRatings;
    if (ratings.isEmpty) return '—';
    final sum = ratings.values.reduce((a, b) => a + b);
    return (sum / ratings.length).toStringAsFixed(1);
  }

  int get reviewsCount => _currentData.userReviews.length;

  int get totalRegisteredUsers => _accounts.length;

  int get totalAllReviewsCount {
    int count = 0;
    for (final data in _userDataByLogin.values) {
      count += data.userReviews.length;
    }
    return count;
  }

  Map<String, int> get genreBreakdown {
    final counts = <String, int>{};
    for (final m in watchedMovies) {
      counts[m.genre] = (counts[m.genre] ?? 0) + 1;
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted);
  }

  String get topGenre {
    final breakdown = genreBreakdown;
    if (breakdown.isEmpty) return 'Դեռ չկա';
    return breakdown.keys.first;
  }

  List<Movie> moviesByActor(String actorName) {
    return movies
        .where((m) => m.cast.any((c) => c.name == actorName))
        .toList();
  }
}

final AppState appState = AppState();