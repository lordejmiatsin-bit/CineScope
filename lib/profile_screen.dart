import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'admin_panel_screen.dart';
import 'app_state.dart';
import 'login_screen.dart';
import 'movie_detail_screen.dart';
import 'poster_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _editUserName() async {
    final controller = TextEditingController(text: appState.userName);
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Փոխել անունը'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Մուտքագրեք նոր անունը',
            filled: true,
            fillColor: const Color(0xFF141414),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Չեղարկել',
                style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Պահպանել',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    controller.dispose();

    if (newName != null && newName.trim().isNotEmpty) {
      await appState.updateUserName(newName);
    }
  }

  Widget _buildGlassCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    double radius = 20,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: const Color.fromRGBO(255, 255, 255, 0.06),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: const Color.fromRGBO(255, 255, 255, 0.13),
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label) {
    return Expanded(
      child: _buildGlassCard(
        radius: 16,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Իմ պրոֆիլը'),
        backgroundColor: Colors.transparent,
        elevation: 0,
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
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF211316),
              Color(0xFF121212),
              Color(0xFF10141A),
            ],
          ),
        ),
        child: ListenableBuilder(
          listenable: appState,
          builder: (context, _) {
            final watched = appState.watchedMovies;
            final breakdown = appState.genreBreakdown;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 104, 16, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildGlassCard(
                    padding: const EdgeInsets.all(20),
                    radius: 22,
                    child: Column(
                      children: [
                        ActorAvatarView(
                          name: appState.userName,
                          radius: 40,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              appState.userName,
                              style: const TextStyle(
                                  fontSize: 21, fontWeight: FontWeight.bold),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit,
                                  size: 18, color: Colors.white60),
                              onPressed: _editUserName,
                            ),
                          ],
                        ),
                        if (appState.isAdmin) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color.fromRGBO(255, 82, 82, 0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.redAccent),
                            ),
                            child: const Text(
                              'ADMIN • Ադմինիստրատոր',
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const AdminPanelScreen()),
                                );
                              },
                              icon: const Icon(Icons.admin_panel_settings),
                              label: const Text('Բացել Ադմին Պանելը'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),
                        Text(
                          'Նախընտրելի ժանրը՝ ${appState.topGenre}',
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildStatCard('${appState.watchedCount}', 'Դիտված ֆիլմ'),
                      const SizedBox(width: 10),
                      _buildStatCard(
                          '${appState.watchlistCount}', 'Դիտելու ցանկ'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildStatCard(
                          appState.averageRating, 'Իմ միջին գնահատ.'),
                      const SizedBox(width: 10),
                      _buildStatCard('${appState.reviewsCount}', 'Կարծիքներ'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildGlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ժանրերի վիճակագրություն',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        if (breakdown.isEmpty)
                          const Text(
                            'Նշեք դիտված ֆիլմեր՝ ձեր նախընտրելի ժանրերն ավտոմատ հաշվելու համար։',
                            style:
                            TextStyle(color: Colors.white54, fontSize: 13),
                          )
                        else
                          ...breakdown.entries.map((e) {
                            final ratio = e.value / appState.watchedCount;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(e.key,
                                          style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600)),
                                      Text('${e.value} ֆիլմ',
                                          style: const TextStyle(
                                              color: Colors.white60,
                                              fontSize: 12)),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 7,
                                    borderRadius: BorderRadius.circular(6),
                                    backgroundColor: const Color.fromRGBO(
                                        255, 255, 255, 0.1),
                                    color: Colors.redAccent,
                                  ),
                                ],
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildGlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Դիտած ֆիլմեր և կարծիքներ (${watched.length})',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        if (watched.isEmpty)
                          const Text(
                            'Դուք դեռ ոչ մի ֆիլմ չեք նշել որպես դիտված։',
                            style:
                            TextStyle(color: Colors.white54, fontSize: 13),
                          )
                        else
                          ...watched.map((movie) {
                            final rating = appState.getUserRating(movie.id);
                            final review = appState.getUserReview(movie.id);

                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: SizedBox(
                                width: 40,
                                height: 54,
                                child: MoviePosterView(
                                  movie: movie,
                                  borderRadius: 8,
                                  compact: true,
                                ),
                              ),
                              title: Text(
                                movie.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (rating != null)
                                    Text(
                                      'Իմ գնահատականը՝ $rating / 10 ★',
                                      style: const TextStyle(
                                          color: Colors.amber, fontSize: 12),
                                    ),
                                  if (review.isNotEmpty)
                                    Text(
                                      '«$review»',
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 12),
                                    ),
                                ],
                              ),
                              trailing: IconButton(
                                tooltip: 'Դարձնել չդիտված',
                                icon: const Icon(Icons.close,
                                    color: Colors.white54, size: 18),
                                onPressed: () async {
                                  await appState.toggleWatched(movie);
                                },
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        MovieDetailScreen(movie: movie),
                                  ),
                                );
                              },
                            );
                          }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildGlassCard(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Դիտված նշելիս հեռացնել ցանկից',
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                        Switch(
                          value: appState.autoRemoveFromWatchlist,
                          thumbColor: WidgetStateProperty.all(Colors.white),
                          activeTrackColor: Colors.redAccent,
                          onChanged: (val) async {
                            HapticFeedback.lightImpact();
                            await appState.setAutoRemoveFromWatchlist(val);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      appState.logout();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                            (route) => false,
                      );
                    },
                    icon: const Icon(Icons.logout_rounded,
                        color: Colors.redAccent),
                    label: const Text(
                      'Դուրս գալ հաշվից',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Colors.redAccent),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
