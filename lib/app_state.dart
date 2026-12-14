import 'package:flutter/material.dart';
import 'movie_data.dart';
import 'movie_model.dart';

class UserAccount {
  final String name;
  final String login;
  final String password;
  final bool isAdmin;

  const UserAccount({
    required this.name,
    required this.login,
    required this.password,
    this.isAdmin = false,
  });
}

class AppState extends ChangeNotifier {
  final List<UserAccount> _accounts = [
    const UserAccount(
      name: 'Ադմինիստրատոր',
      login: 'admin',
      password: 'admin123',
      isAdmin: true,
    ),
    const UserAccount(
      name: 'Իշխան',
      login: 'user',
      password: '1234',
      isAdmin: false,
    ),
  ];

  bool isLoggedIn = false;
  bool isAdmin = false;
  String userName = 'CineScope Օգտատեր';

  final List<Movie> watchlist = [
    movieList[1],
    movieList[2],
  ];

  final Set<int> watchedIds = {1, 2};
  final Map<int, int> userRatings = {1: 9, 2: 9};
  final Map<int, String> userReviews = {
    1: 'Շատ խորը սյուժե և հիանալի երաժշտություն։',
  };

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
    userName = cleanName;
    notifyListeners();
    return null;
  }

  void loginAsGuest() {
    isLoggedIn = true;
    isAdmin = false;
    userName = 'Հյուր';
    notifyListeners();
  }

  void logout() {
    isLoggedIn = false;
    isAdmin = false;
    notifyListeners();
  }

  bool isInWatchlist(int movieId) {
    return watchlist.any((m) => m.id == movieId);
  }

  void toggleWatchlist(Movie movie) {
    if (isInWatchlist(movie.id)) {
      watchlist.removeWhere((m) => m.id == movie.id);
    } else {
      watchlist.add(movie);
    }
    notifyListeners();
  }

  void removeFromWatchlist(int movieId) {
    watchlist.removeWhere((m) => m.id == movieId);
    notifyListeners();
  }

  void restoreToWatchlist(int index, Movie movie) {
    if (isInWatchlist(movie.id)) return;
    final safeIndex = index <= watchlist.length ? index : watchlist.length;
    watchlist.insert(safeIndex, movie);
    notifyListeners();
  }

  bool isWatched(int movieId) => watchedIds.contains(movieId);

  void toggleWatched(Movie movie) {
    if (watchedIds.contains(movie.id)) {
      watchedIds.remove(movie.id);
    } else {
      watchedIds.add(movie.id);
    }
    notifyListeners();
  }

  int? getUserRating(int movieId) => userRatings[movieId];

  String getUserReview(int movieId) => userReviews[movieId] ?? '';

  void saveReviewAndRating({
    required Movie movie,
    required int rating,
    required String review,
  }) {
    watchedIds.add(movie.id);
    userRatings[movie.id] = rating;
    if (review.trim().isNotEmpty) {
      userReviews[movie.id] = review.trim();
    } else {
      userReviews.remove(movie.id);
    }
    notifyListeners();
  }

  void updateUserName(String newName) {
    if (newName.trim().isNotEmpty) {
      userName = newName.trim();
      notifyListeners();
    }
  }

  int get watchedCount => watchedIds.length;

  String get averageRating {
    if (userRatings.isEmpty) return '0.0';
    final sum = userRatings.values.reduce((a, b) => a + b);
    return (sum / userRatings.length).toStringAsFixed(1);
  }

  int get reviewsCount => userReviews.length;

  String get topGenre {
    if (watchedIds.isEmpty) return 'Sci-Fi';
    final counts = <String, int>{};
    for (final movie in movieList) {
      if (watchedIds.contains(movie.id)) {
        counts[movie.genre] = (counts[movie.genre] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return 'Sci-Fi';
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }
}

final AppState appState = AppState();