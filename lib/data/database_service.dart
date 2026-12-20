import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../movie_data.dart';
import '../movie_model.dart';

class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();

  static const String _dbName = 'cinescope.db';
  static const int _dbVersion = 1;

  Future<Database>? _dbFuture;

  Future<Database> get database {
    final existing = _dbFuture;
    if (existing != null) return existing;
    final created = _open();
    _dbFuture = created;
    created.catchError((Object _) {
      if (identical(_dbFuture, created)) _dbFuture = null;
    });
    return created;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createSchema(db);
        await _seedInitialData(db);
      },
      onOpen: (db) async {
        await _ensureSeedData(db);
      },
    );
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        login TEXT NOT NULL UNIQUE COLLATE NOCASE,
        name TEXT NOT NULL,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL,
        is_admin INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE movies (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        genre TEXT NOT NULL,
        rating REAL NOT NULL,
        kinopoisk_rating REAL,
        year INTEGER NOT NULL,
        description TEXT NOT NULL,
        director TEXT NOT NULL DEFAULT '',
        duration TEXT NOT NULL DEFAULT '',
        poster_url TEXT,
        trailer_url TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cast_members (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        movie_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT '',
        photo_url TEXT,
        sort_order INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (movie_id) REFERENCES movies(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('CREATE INDEX idx_cast_movie_id ON cast_members(movie_id)');

    await db.execute('''
      CREATE TABLE watchlist_items (
        user_id INTEGER NOT NULL,
        movie_id INTEGER NOT NULL,
        added_at TEXT NOT NULL,
        PRIMARY KEY (user_id, movie_id),
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (movie_id) REFERENCES movies(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE watched_movies (
        user_id INTEGER NOT NULL,
        movie_id INTEGER NOT NULL,
        watched_at TEXT NOT NULL,
        PRIMARY KEY (user_id, movie_id),
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (movie_id) REFERENCES movies(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE reviews (
        user_id INTEGER NOT NULL,
        movie_id INTEGER NOT NULL,
        rating INTEGER,
        review TEXT,
        updated_at TEXT NOT NULL,
        PRIMARY KEY (user_id, movie_id),
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (movie_id) REFERENCES movies(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE user_settings (
        user_id INTEGER PRIMARY KEY,
        auto_remove_from_watchlist INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE app_meta (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> _seedInitialData(Database db) async {
    final now = DateTime.now().toIso8601String();
    await _insertUserIfMissing(
      db,
      name: 'Ադմինիստրատոր',
      login: 'admin',
      password: 'admin123',
      isAdmin: true,
      createdAt: now,
    );
    await _insertUserIfMissing(
      db,
      name: 'Իշխան',
      login: 'user',
      password: '1234',
      isAdmin: false,
      createdAt: now,
    );
    await _insertUserIfMissing(
      db,
      name: 'Հյուր',
      login: 'guest',
      password: '',
      isAdmin: false,
      createdAt: now,
      isGuest: true,
    );

    for (final movie in movieList) {
      await _insertMovie(db, movie, now);
    }
    await db.insert('app_meta', {'key': 'seed_version', 'value': '1'},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> _ensureSeedData(Database db) async {
    final seedMeta = await db.query(
      'app_meta',
      where: 'key = ?',
      whereArgs: ['seed_version'],
      limit: 1,
    );
    if (seedMeta.isEmpty) {
      await _seedInitialData(db);
    } else {
      final now = DateTime.now().toIso8601String();
      await _insertUserIfMissing(
        db,
        name: 'Ադմինիստրատոր',
        login: 'admin',
        password: 'admin123',
        isAdmin: true,
        createdAt: now,
      );
      await _insertUserIfMissing(
        db,
        name: 'Իշխան',
        login: 'user',
        password: '1234',
        isAdmin: false,
        createdAt: now,
      );
      await _insertUserIfMissing(
        db,
        name: 'Հյուր',
        login: 'guest',
        password: '',
        isAdmin: false,
        createdAt: now,
        isGuest: true,
      );
    }

    await _ensureSeedImageUrls(db);
  }

  Future<void> _ensureSeedImageUrls(Database db) async {
    final meta = await db.query(
      'app_meta',
      where: 'key = ?',
      whereArgs: ['tmdb_urls_seed_v2'],
      limit: 1,
    );
    if (meta.isNotEmpty) return;

    for (final movie in movieList) {
      if (movie.posterUrl != null && movie.posterUrl!.isNotEmpty) {
        await db.update(
          'movies',
          {'poster_url': movie.posterUrl},
          where: "id = ? AND (poster_url IS NULL OR poster_url = '')",
          whereArgs: [movie.id],
        );
      }
      if (movie.trailerUrl != null && movie.trailerUrl!.isNotEmpty) {
        await db.update(
          'movies',
          {'trailer_url': movie.trailerUrl},
          where: "id = ? AND (trailer_url IS NULL OR trailer_url = '')",
          whereArgs: [movie.id],
        );
      }
      for (int i = 0; i < movie.cast.length; i++) {
        final member = movie.cast[i];
        if (member.photoUrl != null && member.photoUrl!.isNotEmpty) {
          await db.update(
            'cast_members',
            {'photo_url': member.photoUrl},
            where:
                "movie_id = ? AND name = ? AND (photo_url IS NULL OR photo_url = '')",
            whereArgs: [movie.id, member.name],
          );
        }
      }
    }

    await db.insert(
      'app_meta',
      {'key': 'tmdb_urls_seed_v2', 'value': '1'},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> _insertMovie(Database db, Movie movie, String createdAt) async {
    await db.insert(
      'movies',
      {
        'id': movie.id,
        'title': movie.title,
        'genre': movie.genre,
        'rating': movie.rating,
        'kinopoisk_rating': movie.kinopoiskRating,
        'year': movie.year,
        'description': movie.description,
        'director': movie.director,
        'duration': movie.duration,
        'poster_url': movie.posterUrl,
        'trailer_url': movie.trailerUrl,
        'created_at': createdAt,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    final existingCast = await db.query(
      'cast_members',
      where: 'movie_id = ?',
      whereArgs: [movie.id],
      limit: 1,
    );
    if (existingCast.isEmpty) {
      for (int i = 0; i < movie.cast.length; i++) {
        final member = movie.cast[i];
        await db.insert('cast_members', {
          'movie_id': movie.id,
          'name': member.name,
          'role': member.role,
          'photo_url': member.photoUrl,
          'sort_order': i,
        });
      }
    }
  }

  Future<void> _insertUserIfMissing(
    Database db, {
    required String name,
    required String login,
    required String password,
    required bool isAdmin,
    required String createdAt,
    bool isGuest = false,
  }) async {
    final normalized = login.trim().toLowerCase();
    final existing = await db.query(
      'users',
      columns: ['id'],
      where: 'LOWER(login) = ?',
      whereArgs: [normalized],
      limit: 1,
    );
    if (existing.isNotEmpty) return;

    final salt = isGuest ? '' : _generateSalt();
    final hash = isGuest ? '' : hashPassword(password, salt);
    final userId = await db.insert('users', {
      'login': normalized,
      'name': name,
      'password_hash': hash,
      'salt': salt,
      'is_admin': isAdmin ? 1 : 0,
      'created_at': createdAt,
    });
    await db.insert('user_settings', {
      'user_id': userId,
      'auto_remove_from_watchlist': 1,
    });
  }

  String _generateSalt({int length = 16}) {
    final random = Random.secure();
    final bytes = List<int>.generate(length, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt$password');
    return sha256.convert(bytes).toString();
  }

  bool verifyPassword(String password, String salt, String expectedHash) {
    if (salt.isEmpty && expectedHash.isEmpty) return false;
    return hashPassword(password, salt) == expectedHash;
  }

  Future<Map<String, Object?>?> getUserByLogin(String login) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'LOWER(login) = ?',
      whereArgs: [login.trim().toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first;
  }

  Future<Map<String, Object?>?> getUserById(int id) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first;
  }

  Future<int> createUser({
    required String name,
    required String login,
    required String password,
    bool isAdmin = false,
  }) async {
    final db = await database;
    final normalized = login.trim().toLowerCase();
    final salt = _generateSalt();
    final hash = hashPassword(password, salt);
    final now = DateTime.now().toIso8601String();
    final userId = await db.insert('users', {
      'login': normalized,
      'name': name.trim(),
      'password_hash': hash,
      'salt': salt,
      'is_admin': isAdmin ? 1 : 0,
      'created_at': now,
    });
    await db.insert('user_settings', {
      'user_id': userId,
      'auto_remove_from_watchlist': 1,
    });
    return userId;
  }

  Future<void> updateUserName(int userId, String newName) async {
    final db = await database;
    await db.update(
      'users',
      {'name': newName.trim()},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<List<Movie>> getAllMovies() async {
    final db = await database;
    final rows = await db.query('movies', orderBy: 'id DESC');
    final movies = <Movie>[];
    for (final row in rows) {
      final castRows = await db.query(
        'cast_members',
        where: 'movie_id = ?',
        whereArgs: [row['id']],
        orderBy: 'sort_order ASC, id ASC',
      );
      movies.add(_movieFromDb(row, castRows));
    }
    movies.sort((a, b) => b.id.compareTo(a.id));
    return movies;
  }

  Movie _movieFromDb(Map<String, Object?> row, List<Map<String, Object?>> castRows) {
    return Movie(
      id: (row['id'] as num).toInt(),
      title: row['title'] as String,
      genre: row['genre'] as String,
      rating: (row['rating'] as num).toDouble(),
      kinopoiskRating: (row['kinopoisk_rating'] as num?)?.toDouble(),
      year: (row['year'] as num).toInt(),
      description: row['description'] as String,
      director: (row['director'] as String?) ?? '',
      duration: (row['duration'] as String?) ?? '',
      posterUrl: row['poster_url'] as String?,
      trailerUrl: row['trailer_url'] as String?,
      cast: castRows
          .map((c) => CastMember(
                name: c['name'] as String,
                role: (c['role'] as String?) ?? '',
                photoUrl: c['photo_url'] as String?,
              ))
          .toList(),
    );
  }

  Future<Movie> insertMovie(Movie movie) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    late int id;
    await db.transaction((txn) async {
      id = await txn.insert('movies', {
        'title': movie.title,
        'genre': movie.genre,
        'rating': movie.rating,
        'kinopoisk_rating': movie.kinopoiskRating,
        'year': movie.year,
        'description': movie.description,
        'director': movie.director,
        'duration': movie.duration,
        'poster_url': movie.posterUrl,
        'trailer_url': movie.trailerUrl,
        'created_at': now,
      });
      for (int i = 0; i < movie.cast.length; i++) {
        final member = movie.cast[i];
        await txn.insert('cast_members', {
          'movie_id': id,
          'name': member.name,
          'role': member.role,
          'photo_url': member.photoUrl,
          'sort_order': i,
        });
      }
    });
    return movie.copyWith(id: id);
  }

  Future<void> updateMovie(Movie movie) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'movies',
        {
          'title': movie.title,
          'genre': movie.genre,
          'rating': movie.rating,
          'kinopoisk_rating': movie.kinopoiskRating,
          'year': movie.year,
          'description': movie.description,
          'director': movie.director,
          'duration': movie.duration,
          'poster_url': movie.posterUrl,
          'trailer_url': movie.trailerUrl,
        },
        where: 'id = ?',
        whereArgs: [movie.id],
      );
      await txn.delete('cast_members', where: 'movie_id = ?', whereArgs: [movie.id]);
      for (int i = 0; i < movie.cast.length; i++) {
        final member = movie.cast[i];
        await txn.insert('cast_members', {
          'movie_id': movie.id,
          'name': member.name,
          'role': member.role,
          'photo_url': member.photoUrl,
          'sort_order': i,
        });
      }
    });
  }

  Future<void> deleteMovie(int movieId) async {
    final db = await database;
    await db.delete('movies', where: 'id = ?', whereArgs: [movieId]);
  }

  Future<List<int>> getWatchlistMovieIds(int userId) async {
    final db = await database;
    final rows = await db.query(
      'watchlist_items',
      columns: ['movie_id'],
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'added_at DESC',
    );
    return rows.map((r) => (r['movie_id'] as num).toInt()).toList();
  }

  Future<void> addToWatchlist(int userId, int movieId) async {
    final db = await database;
    await db.insert(
      'watchlist_items',
      {
        'user_id': userId,
        'movie_id': movieId,
        'added_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removeFromWatchlist(int userId, int movieId) async {
    final db = await database;
    await db.delete(
      'watchlist_items',
      where: 'user_id = ? AND movie_id = ?',
      whereArgs: [userId, movieId],
    );
  }

  Future<void> clearWatchlist(int userId) async {
    final db = await database;
    await db.delete('watchlist_items', where: 'user_id = ?', whereArgs: [userId]);
  }

  Future<Set<int>> getWatchedMovieIds(int userId) async {
    final db = await database;
    final rows = await db.query(
      'watched_movies',
      columns: ['movie_id'],
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return rows.map((r) => (r['movie_id'] as num).toInt()).toSet();
  }

  Future<void> setWatched(int userId, int movieId, bool watched, {bool autoRemove = false}) async {
    final db = await database;
    await db.transaction((txn) async {
      if (watched) {
        await txn.insert(
          'watched_movies',
          {
            'user_id': userId,
            'movie_id': movieId,
            'watched_at': DateTime.now().toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
        if (autoRemove) {
          await txn.delete(
            'watchlist_items',
            where: 'user_id = ? AND movie_id = ?',
            whereArgs: [userId, movieId],
          );
        }
      } else {
        await txn.delete(
          'watched_movies',
          where: 'user_id = ? AND movie_id = ?',
          whereArgs: [userId, movieId],
        );
      }
    });
  }

  Future<Map<int, int>> getUserRatings(int userId) async {
    final db = await database;
    final rows = await db.query(
      'reviews',
      columns: ['movie_id', 'rating'],
      where: 'user_id = ? AND rating IS NOT NULL',
      whereArgs: [userId],
    );
    final map = <int, int>{};
    for (final row in rows) {
      final rating = row['rating'];
      if (rating != null) {
        map[(row['movie_id'] as num).toInt()] = (rating as num).toInt();
      }
    }
    return map;
  }

  Future<Map<int, String>> getUserReviews(int userId) async {
    final db = await database;
    final rows = await db.query(
      'reviews',
      columns: ['movie_id', 'review'],
      where: "user_id = ? AND review IS NOT NULL AND review != ''",
      whereArgs: [userId],
    );
    final map = <int, String>{};
    for (final row in rows) {
      final review = (row['review'] as String?) ?? '';
      if (review.trim().isNotEmpty) {
        map[(row['movie_id'] as num).toInt()] = review;
      }
    }
    return map;
  }

  Future<void> saveReviewAndRating({
    required int userId,
    required int movieId,
    required int rating,
    required String review,
    required bool autoRemove,
  }) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    final trimmedReview = review.trim();
    await db.transaction((txn) async {
      await txn.insert(
        'reviews',
        {
          'user_id': userId,
          'movie_id': movieId,
          'rating': rating,
          'review': trimmedReview.isEmpty ? null : trimmedReview,
          'updated_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.insert(
        'watched_movies',
        {
          'user_id': userId,
          'movie_id': movieId,
          'watched_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      if (autoRemove) {
        await txn.delete(
          'watchlist_items',
          where: 'user_id = ? AND movie_id = ?',
          whereArgs: [userId, movieId],
        );
      }
    });
  }

  Future<void> deleteReview(int userId, int movieId) async {
    final db = await database;
    final rows = await db.query(
      'reviews',
      columns: ['rating'],
      where: 'user_id = ? AND movie_id = ?',
      whereArgs: [userId, movieId],
      limit: 1,
    );
    if (rows.isEmpty) return;
    await db.update(
      'reviews',
      {'review': null, 'updated_at': DateTime.now().toIso8601String()},
      where: 'user_id = ? AND movie_id = ?',
      whereArgs: [userId, movieId],
    );
  }

  Future<void> deleteReviewAndRating(int userId, int movieId) async {
    final db = await database;
    await db.delete(
      'reviews',
      where: 'user_id = ? AND movie_id = ?',
      whereArgs: [userId, movieId],
    );
  }

  Future<bool> getAutoRemoveFromWatchlist(int userId) async {
    final db = await database;
    final rows = await db.query(
      'user_settings',
      columns: ['auto_remove_from_watchlist'],
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return true;
    return ((rows.first['auto_remove_from_watchlist'] as num?)?.toInt() ?? 1) == 1;
  }

  Future<void> setAutoRemoveFromWatchlist(int userId, bool value) async {
    final db = await database;
    await db.insert(
      'user_settings',
      {
        'user_id': userId,
        'auto_remove_from_watchlist': value ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<MovieReviewEntryData>> getOtherReviewsForMovie(int movieId, int? currentUserId) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT r.user_id, r.rating, r.review, u.name as author_name, u.login as author_login
      FROM reviews r
      INNER JOIN users u ON u.id = r.user_id
      WHERE r.movie_id = ?
        AND (? IS NULL OR r.user_id != ?)
        AND ((r.review IS NOT NULL AND TRIM(r.review) != '') OR r.rating IS NOT NULL)
      ORDER BY r.updated_at DESC
    ''', [movieId, currentUserId, currentUserId]);

    return rows.map((row) {
      return MovieReviewEntryData(
        authorName: (row['author_name'] as String?) ?? (row['author_login'] as String?) ?? 'User',
        authorLogin: (row['author_login'] as String?) ?? '',
        rating: (row['rating'] as num?)?.toInt() ?? 0,
        review: (row['review'] as String?) ?? '',
      );
    }).toList();
  }

  Future<int> getTotalUsersCount() async {
    final db = await database;
    return Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM users WHERE LOWER(login) != ?', ['guest']),
        ) ??
        0;
  }

  Future<int> getTotalReviewsCount() async {
    final db = await database;
    return Sqflite.firstIntValue(
          await db.rawQuery(
            "SELECT COUNT(*) FROM reviews WHERE review IS NOT NULL AND TRIM(review) != ''",
          ),
        ) ??
        0;
  }
}

class MovieReviewEntryData {
  final String authorName;
  final String authorLogin;
  final int rating;
  final String review;

  const MovieReviewEntryData({
    required this.authorName,
    required this.authorLogin,
    required this.rating,
    required this.review,
  });
}


