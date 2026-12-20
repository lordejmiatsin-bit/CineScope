import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_state.dart';
import 'movie_model.dart';
import 'poster_widgets.dart';

class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  void _openMovieForm(BuildContext context, {Movie? existingMovie}) {
    showDialog(
      context: context,
      builder: (_) => _MovieFormDialog(existingMovie: existingMovie),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Movie movie) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Ջնջել ֆիլմը'),
        content: Text(
            'Վստա՞հ եք, որ ուզում եք ջնջել «${movie.title}»-ը կատալոգից։'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Չեղարկել',
                style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ջնջել', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      await appState.deleteMovie(movie.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF242424),
            behavior: SnackBarBehavior.floating,
            content: Text('«${movie.title}»-ը ջնջվեց կատալոգից',
                style: const TextStyle(color: Colors.white)),
          ),
        );
      }
    }
  }

  Widget _miniStat(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color.fromRGBO(255, 255, 255, 0.08),
          ),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.redAccent,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(color: Colors.white60, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ադմին Պանել 🛠️'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
        onPressed: () => _openMovieForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Ավելացնել ֆիլմ'),
      ),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final movies = appState.movies;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                child: Row(
                  children: [
                    _miniStat('${movies.length}', 'Ֆիլմեր'),
                    const SizedBox(width: 10),
                    _miniStat('${appState.totalRegisteredUsers}', 'Օգտատերեր'),
                    const SizedBox(width: 10),
                    _miniStat('${appState.totalAllReviewsCount}', 'Կարծիքներ'),
                  ],
                ),
              ),
              Expanded(
                child: movies.isEmpty
                    ? const Center(
                  child: Text(
                    'Կատալոգը դատարկ է',
                    style: TextStyle(color: Colors.white54),
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                  itemCount: movies.length,
                  itemBuilder: (context, index) {
                    final movie = movies[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color:
                          const Color.fromRGBO(255, 255, 255, 0.08),
                        ),
                      ),
                      child: ListTile(
                        leading: SizedBox(
                          width: 42,
                          height: 56,
                          child: MoviePosterView(
                            movie: movie,
                            borderRadius: 8,
                            compact: true,
                          ),
                        ),
                        title: Text(
                          movie.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${movie.genre} • ${movie.year} • ★ ${movie.rating.toStringAsFixed(1)}',
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 12),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined,
                                  color: Colors.amber),
                              onPressed: () => _openMovieForm(
                                context,
                                existingMovie: movie,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.redAccent),
                              onPressed: () =>
                                  _confirmDelete(context, movie),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MovieFormDialog extends StatefulWidget {
  final Movie? existingMovie;

  const _MovieFormDialog({this.existingMovie});

  @override
  State<_MovieFormDialog> createState() => _MovieFormDialogState();
}

class _MovieFormDialogState extends State<_MovieFormDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _genreController;
  late final TextEditingController _yearController;
  late final TextEditingController _ratingController;
  late final TextEditingController _directorController;
  late final TextEditingController _durationController;
  late final TextEditingController _descController;
  late final TextEditingController _castController;
  late final TextEditingController _posterController;
  late final TextEditingController _trailerController;

  String? _errorText;

  @override
  void initState() {
    super.initState();
    final m = widget.existingMovie;
    _titleController = TextEditingController(text: m?.title ?? '');
    _genreController = TextEditingController(text: m?.genre ?? '');
    _yearController =
        TextEditingController(text: m != null ? '${m.year}' : '2024');
    _ratingController = TextEditingController(
        text: m != null ? m.rating.toStringAsFixed(1) : '8.0');
    _directorController = TextEditingController(text: m?.director ?? '');
    _durationController = TextEditingController(text: m?.duration ?? '');
    _descController = TextEditingController(text: m?.description ?? '');
    _castController = TextEditingController(
      text: m != null ? m.cast.map((c) => c.name).join(', ') : '',
    );
    _posterController = TextEditingController(text: m?.posterUrl ?? '');
    _trailerController = TextEditingController(text: m?.trailerUrl ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _genreController.dispose();
    _yearController.dispose();
    _ratingController.dispose();
    _directorController.dispose();
    _durationController.dispose();
    _descController.dispose();
    _castController.dispose();
    _posterController.dispose();
    _trailerController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final genre = _genreController.text.trim();
    final year = int.tryParse(_yearController.text.trim());
    final rating = double.tryParse(_ratingController.text.trim());
    final desc = _descController.text.trim();

    if (title.isEmpty || genre.isEmpty || desc.isEmpty) {
      setState(() => _errorText = 'Լրացրեք անվանումը, ժանրը և նկարագրությունը');
      return;
    }
    if (year == null || year < 1900 || year > 2035) {
      setState(() => _errorText = 'Մուտքագրեք ճիշտ տարեթիվ (1900-2035)');
      return;
    }
    if (rating == null || rating < 1 || rating > 10) {
      setState(() => _errorText = 'Գնահատականը պետք է լինի 1.0 - 10.0');
      return;
    }

    final castList = _castController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .map((name) => CastMember(name: name, role: 'Դերասան'))
        .toList();

    final poster = _posterController.text.trim();
    final trailer = _trailerController.text.trim();

    if (widget.existingMovie == null) {
      await appState.addMovie(
        title: title,
        genre: genre,
        year: year,
        rating: rating,
        description: desc,
        director: _directorController.text,
        duration: _durationController.text,
        posterUrl: poster.isEmpty ? null : poster,
        trailerUrl: trailer.isEmpty ? null : trailer,
        cast: castList,
      );
    } else {
      await appState.updateMovie(
        widget.existingMovie!.copyWith(
          title: title,
          genre: genre,
          year: year,
          rating: rating,
          kinopoiskRating: rating,
          director: _directorController.text.trim(),
          duration: _durationController.text.trim(),
          description: desc,
          posterUrl: poster.isEmpty ? null : poster,
          trailerUrl: trailer.isEmpty ? null : trailer,
          cast: castList,
        ),
      );
    }

    HapticFeedback.mediumImpact();
    if (mounted) Navigator.pop(context);
  }

  InputDecoration _inputDec(String label) => InputDecoration(
    labelText: label,
    filled: true,
    fillColor: const Color(0xFF141414),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingMovie != null;

    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E1E),
      title: Text(isEdit ? 'Խմբագրել ֆիլմը' : 'Նոր ֆիլմ ավելացնել'),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_errorText != null) ...[
                Text(
                  _errorText!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                ),
                const SizedBox(height: 10),
              ],
              TextField(
                  controller: _titleController,
                  decoration: _inputDec('Ֆիլմի անվանումը')),
              const SizedBox(height: 10),
              TextField(
                  controller: _genreController,
                  decoration: _inputDec('Ժանր (օր.՝ Sci-Fi, Action)')),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _yearController,
                      keyboardType: TextInputType.number,
                      decoration: _inputDec('Տարեթիվ'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _ratingController,
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                      decoration: _inputDec('Ռեյտինգ (1-10)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _directorController,
                      decoration: _inputDec('Ռեժիսոր'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _durationController,
                      decoration: _inputDec('Տևողություն (օր.՝ 2 ժ 15 ր)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _descController,
                maxLines: 3,
                decoration: _inputDec('Նկարագրություն'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _castController,
                decoration: _inputDec('Դերասաններ (ստորակետով բաժանված)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _posterController,
                decoration: _inputDec('Պաստառի նկարի URL (ըստ ցանկության)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _trailerController,
                decoration:
                _inputDec('YouTube թրեյլերի հղում (ըստ ցանկության)'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Չեղարկել',
              style: TextStyle(color: Colors.white70)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
          onPressed: _save,
          child: Text(isEdit ? 'Պահպանել' : 'Ավելացնել',
              style: const TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
