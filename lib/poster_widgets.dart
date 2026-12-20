import 'package:flutter/material.dart';
import 'movie_model.dart';

class _PosterPalette {
  final List<Color> colors;
  final Color accent;
  final IconData emblem;

  const _PosterPalette({
    required this.colors,
    required this.accent,
    required this.emblem,
  });
}

_PosterPalette _paletteForMovie(Movie movie) {
  switch (movie.id) {
    case 1: // Inception
      return const _PosterPalette(
        colors: [Color(0xFF102542), Color(0xFF2B1221), Color(0xFF0D0D12)],
        accent: Color(0xFFFF5252),
        emblem: Icons.layers_rounded,
      );
    case 2: // Interstellar
      return const _PosterPalette(
        colors: [Color(0xFF0B132B), Color(0xFF1C2541), Color(0xFF2A1B0E)],
        accent: Color(0xFFFFB74D),
        emblem: Icons.public_rounded,
      );
    case 3: // The Dark Knight
      return const _PosterPalette(
        colors: [Color(0xFF161A22), Color(0xFF263238), Color(0xFF090A0D)],
        accent: Color(0xFFFF6E40),
        emblem: Icons.shield_moon_rounded,
      );
    case 4: // Joker
      return const _PosterPalette(
        colors: [Color(0xFF0E3B36), Color(0xFF4A151B), Color(0xFF121212)],
        accent: Color(0xFFFF5252),
        emblem: Icons.theater_comedy_rounded,
      );
    case 5: // The Matrix
      return const _PosterPalette(
        colors: [Color(0xFF072214), Color(0xFF0D3B22), Color(0xFF060A08)],
        accent: Color(0xFF00E676),
        emblem: Icons.terminal_rounded,
      );
    case 6: // Gladiator
      return const _PosterPalette(
        colors: [Color(0xFF3E2723), Color(0xFF5D291E), Color(0xFF140D0B)],
        accent: Color(0xFFFFCA28),
        emblem: Icons.account_balance_rounded,
      );
    case 7: // Mad Max
      return const _PosterPalette(
        colors: [Color(0xFF5D200B), Color(0xFF8D3B14), Color(0xFF1A0F0A)],
        accent: Color(0xFFFF9100),
        emblem: Icons.local_fire_department_rounded,
      );
    case 8: // Forrest Gump
      return const _PosterPalette(
        colors: [Color(0xFF1B3A57), Color(0xFF3D5A80), Color(0xFF181C24)],
        accent: Color(0xFF80D8FF),
        emblem: Icons.directions_run_rounded,
      );
    case 9: // Shawshank
      return const _PosterPalette(
        colors: [Color(0xFF1B263B), Color(0xFF415A77), Color(0xFF0D1B2A)],
        accent: Color(0xFFFFD54F),
        emblem: Icons.vpn_key_rounded,
      );
    case 10: // Dune
      return const _PosterPalette(
        colors: [Color(0xFF4E2A14), Color(0xFF7B441E), Color(0xFF18110B)],
        accent: Color(0xFFFFAB40),
        emblem: Icons.wb_sunny_rounded,
      );
    default:
      return const _PosterPalette(
        colors: [Color(0xFF3B1218), Color(0xFF1A1A22), Color(0xFF0E0E10)],
        accent: Colors.redAccent,
        emblem: Icons.movie_creation_rounded,
      );
  }
}

class MoviePosterView extends StatelessWidget {
  final Movie movie;
  final double borderRadius;
  final bool compact;

  const MoviePosterView({
    super.key,
    required this.movie,
    this.borderRadius = 12,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasUrl = movie.posterUrl != null && movie.posterUrl!.trim().isNotEmpty;

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: hasUrl
          ? Image.network(
        movie.posterUrl!.trim(),
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _buildArtPoster(isLoading: true);
        },
        errorBuilder: (_, __, ___) => _buildArtPoster(),
      )
          : _buildArtPoster(),
    );
  }

  Widget _buildArtPoster({bool isLoading = false}) {
    final palette = _paletteForMovie(movie);

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.colors,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: compact ? -15 : -30,
            right: compact ? -15 : -25,
            child: Container(
              width: compact ? 55 : 130,
              height: compact ? 55 : 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color.fromRGBO(
                      (palette.accent.r * 255).round(),
                      (palette.accent.g * 255).round(),
                      (palette.accent.b * 255).round(),
                      0.32,
                    ),
                    const Color.fromRGBO(0, 0, 0, 0.0),
                  ],
                ),
              ),
            ),
          ),
          if (!compact)
            Positioned(
              left: 10,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(0, 0, 0, 0.45),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: const Color.fromRGBO(255, 255, 255, 0.14),
                  ),
                ),
                child: Text(
                  '${movie.year}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),
          Center(
            child: isLoading
                ? SizedBox(
              width: compact ? 18 : 26,
              height: compact ? 18 : 26,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: palette.accent,
              ),
            )
                : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(compact ? 8 : 16),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color.fromRGBO(255, 255, 255, 0.08),
                    border: Border.all(
                      color: const Color.fromRGBO(255, 255, 255, 0.18),
                    ),
                  ),
                  child: Icon(
                    palette.emblem,
                    size: compact ? 22 : 42,
                    color: palette.accent,
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      movie.genre.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.8,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ActorAvatarView extends StatelessWidget {
  final String name;
  final String? photoUrl;
  final double radius;

  const ActorAvatarView({
    super.key,
    required this.name,
    this.photoUrl,
    this.radius = 24,
  });

  String _initials() {
    final parts =
    name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  Color _avatarColor() {
    const palette = [
      Color(0xFFD32F2F),
      Color(0xFF1976D2),
      Color(0xFF7B1FA2),
      Color(0xFF00796B),
      Color(0xFFE65100),
      Color(0xFF5D4037),
    ];
    final hash = name.codeUnits.fold<int>(0, (a, b) => a + b);
    return palette[hash % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final hasUrl = photoUrl != null && photoUrl!.trim().isNotEmpty;

    if (hasUrl) {
      return ClipOval(
        child: Image.network(
          photoUrl!.trim(),
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return _buildFallback();
          },
          errorBuilder: (_, __, ___) => _buildFallback(),
        ),
      );
    }

    return _buildFallback();
  }

  Widget _buildFallback() {
    final base = _avatarColor();
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [base, const Color(0xFF1A1A1A)],
        ),
        border: Border.all(
          color: const Color.fromRGBO(255, 255, 255, 0.25),
          width: 1.2,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        _initials(),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.72,
        ),
      ),
    );
  }
}
