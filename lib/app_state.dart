import 'package:flutter/material.dart';

import 'data/database_service.dart';
import 'movie_data.dart';
import 'movie_model.dart';

enum MovieSortMode { defaultOrder, highestRating, newestYear, alphabetical }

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
  final DatabaseService _db = DatabaseService.instance;

  List<Movie> movies = List<Movie>.from(movieList);

  int? _currentUserId;
  bool isLoggedIn = false;
  bool isAdmin = false;
  String userName = 'Հյուր';
  bool isInitialized = false;

  String searchQuery = '';
  String selectedGenre = 'Բոլորը';
  MovieSortMode sortMode = MovieSortMode.defaultOrder;

  final Map<int, List<MovieReviewEntry>> _otherReviewsCache = {};
  int _totalRegisteredUsers = 0;
  int _totalAllReviewsCount = 0;

  _UserData _currentData = _UserData();

  Future<void> init() async {
    if (isInitialized) return;
    await _db.database;
    await reloadMovies();
    await refreshGlobalStats();
    isInitialized = true;
    notifyListeners();
  }

  Future<void> reloadMovies() async {
    movies = await _db.getAllMovies();
    _refreshCurrentWatchlistRefs();
    notifyListeners();
  }

  Future<void> refreshGlobalStats() async {
    _totalRegisteredUsers = await _db.getTotalUsersCount();
    _totalAllReviewsCount = await _db.getTotalReviewsCount();
  }

  void _refreshCurrentWatchlistRefs() {
    final byId = {for (final m in movies) m.id: m};
    final updated = <Movie>[];
    for (final item in _currentData.watchlist) {
      final fresh = byId[item.id];
      if (fresh != null) updated.add(fresh);
    }
    _currentData.watchlist
      ..clear()
      ..addAll(updated);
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

  Future<String?> login(String loginInput, String passwordInput) async {
    final cleanLogin = loginInput.trim().toLowerCase();
    final cleanPass = passwordInput.trim();

    if (cleanLogin.isEmpty || cleanPass.isEmpty) {
      return 'Խնդրում ենք լրացնել բոլոր դաշտերը';
    }

    final user = await _db.getUserByLogin(cleanLogin);
    if (user == null) {
      return 'Սխալ մուտքանուն կամ գաղտնաբառ';
    }

    final salt = (user['salt'] as String?) ?? '';
    final hash = (user['password_hash'] as String?) ?? '';
    if (!_db.verifyPassword(cleanPass, salt, hash)) {
      return 'Սխալ մուտքանուն կամ գաղտնաբառ';
    }

    await _setCurrentUserFromRow(user);
    notifyListeners();
    return null;
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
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

    final existing = await _db.getUserByLogin(cleanEmail);
    if (existing != null) {
      return 'Այս մուտքանունը արդեն զբաղված է';
    }

    final userId = await _db.createUser(
      name: cleanName,
      login: cleanEmail,
      password: cleanPass,
      isAdmin: false,
    );
    final user = await _db.getUserById(userId);
    if (user != null) {
      await _setCurrentUserFromRow(user);
    } else {
      isLoggedIn = true;
      isAdmin = false;
      _currentUserId = userId;
      userName = cleanName;
      _currentData = _UserData();
    }
    await refreshGlobalStats();
    notifyListeners();
    return null;
  }

  Future<void> loginAsGuest() async {
    final user = await _db.getUserByLogin('guest');
    if (user != null) {
      await _setCurrentUserFromRow(user);
    } else {
      isLoggedIn = true;
      isAdmin = false;
      _currentUserId = null;
      userName = 'Հյուր';
      _currentData = _UserData();
    }
    notifyListeners();
  }

  Future<void> _setCurrentUserFromRow(Map<String, Object?> user) async {
    _currentUserId = (user['id'] as num).toInt();
    userName = (user['name'] as String?) ?? 'Հյուր';
    isAdmin = ((user['is_admin'] as num?)?.toInt() ?? 0) == 1;
    isLoggedIn = true;
    await _loadCurrentUserData();
  }

  Future<void> _loadCurrentUserData() async {
    final userId = _currentUserId;
    if (userId == null) {
      _currentData = _UserData();
      return;
    }

    final data = _UserData();
    data.autoRemoveFromWatchlist = await _db.getAutoRemoveFromWatchlist(userId);
    final watchlistIds = await _db.getWatchlistMovieIds(userId);
    final byId = {for (final m in movies) m.id: m};
    for (final id in watchlistIds) {
      final movie = byId[id];
      if (movie != null) data.watchlist.add(movie);
    }
    data.watchedIds
      ..clear()
      ..addAll(await _db.getWatchedMovieIds(userId));
    data.userRatings
      ..clear()
      ..addAll(await _db.getUserRatings(userId));
    data.userReviews
      ..clear()
      ..addAll(await _db.getUserReviews(userId));
    _currentData = data;
  }

  void logout() {
    isLoggedIn = false;
    isAdmin = false;
    _currentUserId = null;
    userName = 'Հյուր';
    _currentData = _UserData();
    _otherReviewsCache.clear();
    notifyListeners();
  }

  Future<void> updateUserName(String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    userName = trimmed;
    final userId = _currentUserId;
    if (userId != null) {
      await _db.updateUserName(userId, trimmed);
    }
    notifyListeners();
  }

  // === EMIL (DB): Ֆիլմերի CRUD (movies աղյուսակ) ===

  Future<void> addMovie({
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
  }) async {
    final newMovie = Movie(
      id: 0,
      title: title.trim(),
      genre: genre.trim(),
      year: year,
      rating: rating,
      kinopoiskRating: rating,
      description: description.trim(),
      director: director.trim(),
      duration: duration.trim(),
      posterUrl: (posterUrl != null && posterUrl.trim().isNotEmpty) ? posterUrl.trim() : null,
      trailerUrl: (trailerUrl != null && trailerUrl.trim().isNotEmpty) ? trailerUrl.trim() : null,
      cast: cast,
    );

    final inserted = await _db.insertMovie(newMovie);
    movies.insert(0, inserted);
    notifyListeners();
  }

  Future<void> updateMovie(Movie updated) async {
    await _db.updateMovie(updated);
    final idx = movies.indexWhere((m) => m.id == updated.id);
    if (idx != -1) {
      movies[idx] = updated;
    } else {
      movies.insert(0, updated);
    }
    _refreshCurrentWatchlistRefs();
    notifyListeners();
  }

  Future<void> deleteMovie(int movieId) async {
    await _db.deleteMovie(movieId);
    movies.removeWhere((m) => m.id == movieId);
    _currentData.watchlist.removeWhere((m) => m.id == movieId);
    _currentData.watchedIds.remove(movieId);
    _currentData.userRatings.remove(movieId);
    _currentData.userReviews.remove(movieId);
    _otherReviewsCache.remove(movieId);
    await refreshGlobalStats();
    notifyListeners();
  }

  // === EMIL (DB): Watchlist, Դիտված և Կարծիքներ ===

  List<Movie> get watchlist => _currentData.watchlist;

  bool isInWatchlist(int movieId) {
    return _currentData.watchlist.any((m) => m.id == movieId);
  }

  Future<void> toggleWatchlist(Movie movie) async {
    final userId = _currentUserId;
    if (isInWatchlist(movie.id)) {
      _currentData.watchlist.removeWhere((m) => m.id == movie.id);
      if (userId != null) {
        await _db.removeFromWatchlist(userId, movie.id);
      }
    } else {
      _currentData.watchlist.add(movie);
      if (userId != null) {
        await _db.addToWatchlist(userId, movie.id);
      }
    }
    notifyListeners();
  }

  Future<void> removeFromWatchlist(int movieId) async {
    _currentData.watchlist.removeWhere((m) => m.id == movieId);
    final userId = _currentUserId;
    if (userId != null) {
      await _db.removeFromWatchlist(userId, movieId);
    }
    notifyListeners();
  }

  Future<void> restoreToWatchlist(int index, Movie movie) async {
    if (isInWatchlist(movie.id)) return;
    final safeIndex = index <= _currentData.watchlist.length ? index : _currentData.watchlist.length;
    _currentData.watchlist.insert(safeIndex, movie);
    final userId = _currentUserId;
    if (userId != null) {
      await _db.addToWatchlist(userId, movie.id);
    }
    notifyListeners();
  }

  Future<void> clearWatchlist() async {
    _currentData.watchlist.clear();
    final userId = _currentUserId;
    if (userId != null) {
      await _db.clearWatchlist(userId);
    }
    notifyListeners();
  }

  bool isWatched(int movieId) => _currentData.watchedIds.contains(movieId);

  Future<void> toggleWatched(Movie movie) async {
    final userId = _currentUserId;
    final newValue = !_currentData.watchedIds.contains(movie.id);
    if (newValue) {
      _currentData.watchedIds.add(movie.id);
      if (_currentData.autoRemoveFromWatchlist) {
        _currentData.watchlist.removeWhere((m) => m.id == movie.id);
      }
    } else {
      _currentData.watchedIds.remove(movie.id);
    }
    if (userId != null) {
      await _db.setWatched(
        userId,
        movie.id,
        newValue,
        autoRemove: _currentData.autoRemoveFromWatchlist,
      );
    }
    notifyListeners();
  }

  int? getUserRating(int movieId) => _currentData.userRatings[movieId];

  String getUserReview(int movieId) => _currentData.userReviews[movieId] ?? '';

  Future<void> saveReviewAndRating({
    required Movie movie,
    required int rating,
    required String review,
  }) async {
    final userId = _currentUserId;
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
    if (userId != null) {
      await _db.saveReviewAndRating(
        userId: userId,
        movieId: movie.id,
        rating: rating,
        review: review,
        autoRemove: _currentData.autoRemoveFromWatchlist,
      );
    }
    await refreshGlobalStats();
    notifyListeners();
  }

  Future<void> deleteReview(int movieId) async {
    final userId = _currentUserId;
    _currentData.userReviews.remove(movieId);
    if (userId != null) {
      await _db.deleteReview(userId, movieId);
    }
    await refreshGlobalStats();
    notifyListeners();
  }

  bool get autoRemoveFromWatchlist => _currentData.autoRemoveFromWatchlist;

  Future<void> setAutoRemoveFromWatchlist(bool value) async {
    _currentData.autoRemoveFromWatchlist = value;
    final userId = _currentUserId;
    if (userId != null) {
      await _db.setAutoRemoveFromWatchlist(userId, value);
    }
    notifyListeners();
  }

  List<MovieReviewEntry> otherReviewsForMovie(int movieId) {
    return _otherReviewsCache[movieId] ?? const [];
  }

  Future<void> loadOtherReviewsForMovie(int movieId) async {
    final rows = await _db.getOtherReviewsForMovie(movieId, _currentUserId);
    _otherReviewsCache[movieId] = rows
        .map((r) => MovieReviewEntry(
              authorName: r.authorName,
              authorLogin: r.authorLogin,
              rating: r.rating,
              review: r.review,
            ))
        .toList();
    notifyListeners();
  }

  List<Movie> get watchedMovies {
    return movies.where((m) => _currentData.watchedIds.contains(m.id)).toList();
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

  int get totalRegisteredUsers => _totalRegisteredUsers;

  int get totalAllReviewsCount => _totalAllReviewsCount;

  Map<String, int> get genreBreakdown {
    final counts = <String, int>{};
    for (final m in watchedMovies) {
      counts[m.genre] = (counts[m.genre] ?? 0) + 1;
    }
    final sorted = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted);
  }

  String get topGenre {
    final breakdown = genreBreakdown;
    if (breakdown.isEmpty) return 'Դեռ չկա';
    return breakdown.keys.first;
  }

  List<Movie> moviesByActor(String actorName) {
    return movies.where((m) => m.cast.any((c) => c.name == actorName)).toList();
  }
}

final AppState appState = AppState();
