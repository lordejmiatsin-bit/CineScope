import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_state.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'watchlist_screen.dart';
import 'profile_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await appState.init();
  runApp(const CineScopeApp());
}

class CineScopeApp extends StatelessWidget {
  const CineScopeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CineScope',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      builder: (context, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 520) {
              return Container(
                color: const Color(0xFF070709),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Container(
                  constraints:
                  const BoxConstraints(maxWidth: 420, maxHeight: 880),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: const Color.fromRGBO(255, 255, 255, 0.12),
                      width: 1.5,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color.fromRGBO(0, 0, 0, 0.75),
                        blurRadius: 40,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: child,
                ),
              );
            }
            return child ?? const SizedBox.shrink();
          },
        );
      },
      home: const LoginScreen(),
    );
  }
}

class MainWrapperScreen extends StatefulWidget {
  const MainWrapperScreen({super.key});

  @override
  State<MainWrapperScreen> createState() => _MainWrapperScreenState();
}

class _MainWrapperScreenState extends State<MainWrapperScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  int _previousIndex = 0;
  double? _dragNormalizedPos;
  late final AnimationController _liquidController;

  final List<Widget> _screens = const [
    HomeScreen(),
    WatchlistScreen(),
    ProfileScreen(),
  ];

  final List<IconData> _icons = const [
    Icons.home_rounded,
    Icons.bookmark_rounded,
    Icons.person_rounded,
  ];

  @override
  void initState() {
    super.initState();
    _liquidController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
  }

  @override
  void dispose() {
    _liquidController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _currentIndex && _dragNormalizedPos == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      _previousIndex = _currentIndex;
      _currentIndex = index;
      _dragNormalizedPos = null;
    });
    _liquidController.forward(from: 0.0);
  }

  void _handleDragUpdate(DragUpdateDetails details, double totalWidth) {
    final tabWidth = totalWidth / _icons.length;
    final rawIndex =
    ((details.localPosition.dx - tabWidth * 0.5) / tabWidth).clamp(
      0.0,
      (_icons.length - 1).toDouble(),
    );

    final nearestIndex = rawIndex.round();
    if (nearestIndex != _currentIndex) {
      HapticFeedback.selectionClick();
      setState(() {
        _previousIndex = _currentIndex;
        _currentIndex = nearestIndex;
        _dragNormalizedPos = rawIndex;
      });
    } else {
      setState(() {
        _dragNormalizedPos = rawIndex;
      });
    }
  }

  void _handleDragEnd(DragEndDetails details) {
    if (_dragNormalizedPos == null) return;
    final targetIndex = _dragNormalizedPos!.round();
    setState(() {
      _previousIndex = _currentIndex;
      _currentIndex = targetIndex;
      _dragNormalizedPos = null;
    });
    _liquidController.forward(from: 0.35);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) =>
            FadeTransition(opacity: animation, child: child),
        child: KeyedSubtree(
          key: ValueKey<int>(_currentIndex),
          child: _screens[_currentIndex],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(
          48,
          0,
          48,
          bottomInset > 0 ? bottomInset : 18,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              height: 64,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.fromRGBO(255, 255, 255, 0.14),
                    Color.fromRGBO(26, 26, 26, 0.68),
                  ],
                ),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: const Color.fromRGBO(255, 255, 255, 0.18),
                  width: 1.2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromRGBO(0, 0, 0, 0.55),
                    blurRadius: 28,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final totalWidth = constraints.maxWidth;
                  final tabWidth = totalWidth / _icons.length;

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragUpdate: (details) =>
                        _handleDragUpdate(details, totalWidth),
                    onHorizontalDragEnd: _handleDragEnd,
                    child: Stack(
                      children: [
                        AnimatedBuilder(
                          animation: _liquidController,
                          builder: (context, _) {
                            final isDragging = _dragNormalizedPos != null;
                            final t = Curves.easeInOutCubic.transform(
                              _liquidController.value,
                            );

                            final double currentPos;
                            final double stretch;

                            if (isDragging) {
                              currentPos = _dragNormalizedPos!;
                              stretch = 0.65;
                            } else {
                              currentPos = lerpDouble(
                                _previousIndex.toDouble(),
                                _currentIndex.toDouble(),
                                t,
                              ) ??
                                  _currentIndex.toDouble();
                              stretch = sin(t * pi);
                            }

                            final baseLeft = currentPos * tabWidth;
                            final extraWidth = stretch * (tabWidth * 0.28);
                            final direction =
                                (_currentIndex - _previousIndex).sign;

                            final left = (baseLeft -
                                (direction >= 0
                                    ? extraWidth * 0.35
                                    : extraWidth * 0.65))
                                .clamp(
                              0.0,
                              totalWidth - (tabWidth + extraWidth),
                            );

                            return Positioned(
                              left: left,
                              top: 0,
                              bottom: 0,
                              width: tabWidth + extraWidth,
                              child: Transform.scale(
                                scaleY: 1.0 - stretch * 0.12,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color.fromRGBO(255, 82, 82, 0.42),
                                        Color.fromRGBO(255, 82, 82, 0.18),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(26),
                                    border: Border.all(
                                      color:
                                      const Color.fromRGBO(255, 82, 82, 0.6),
                                      width: 1.1,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color:
                                        Color.fromRGBO(255, 82, 82, 0.32),
                                        blurRadius: 16,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        Row(
                          children: List.generate(_icons.length, (index) {
                            final isSelected = index == _currentIndex;

                            return Expanded(
                              child: GestureDetector(
                                onTap: () => _selectTab(index),
                                behavior: HitTestBehavior.opaque,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    AnimatedScale(
                                      scale: isSelected ? 1.12 : 0.96,
                                      duration:
                                      const Duration(milliseconds: 240),
                                      curve: Curves.easeOutBack,
                                      child: Icon(
                                        _icons[index],
                                        size: 24,
                                        color: isSelected
                                            ? Colors.white
                                            : const Color.fromRGBO(
                                            255, 255, 255, 0.55),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    AnimatedContainer(
                                      duration:
                                      const Duration(milliseconds: 240),
                                      curve: Curves.easeOutCubic,
                                      width: isSelected ? 14 : 0,
                                      height: 3,
                                      decoration: BoxDecoration(
                                        color: Colors.redAccent,
                                        borderRadius: BorderRadius.circular(2),
                                        boxShadow: isSelected
                                            ? const [
                                          BoxShadow(
                                            color: Color.fromRGBO(
                                                255, 82, 82, 0.8),
                                            blurRadius: 6,
                                          ),
                                        ]
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
