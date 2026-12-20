import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'app_state.dart';
import 'main.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _loginController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _loginFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  late final AnimationController _ambientCtrl;
  late final AnimationController _entranceCtrl;

  bool _isRegisterMode = false;
  bool _obscurePassword = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();

    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();
  }

  @override
  void dispose() {
    _ambientCtrl.dispose();
    _entranceCtrl.dispose();
    _nameController.dispose();
    _loginController.dispose();
    _passwordController.dispose();
    _nameFocus.dispose();
    _loginFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        padding: EdgeInsets.zero,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(210, 48, 56, 0.85),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color.fromRGBO(255, 255, 255, 0.28),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromRGBO(255, 82, 82, 0.35),
                    blurRadius: 20,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _goToHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainWrapperScreen()),
    );
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();
    HapticFeedback.mediumImpact();
    final loginText = _loginController.text.trim();
    final password = _passwordController.text.trim();

    setState(() => _isSubmitting = true);
    String? error;
    try {
      if (_isRegisterMode) {
        error = await appState.register(
          name: _nameController.text,
          email: loginText,
          password: password,
        );
      } else {
        error = await appState.login(loginText, password);
      }
    } catch (_) {
      error = 'Չհաջողվեց մուտք գործել: Կրկին փորձեք:';
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (error != null) {
      _showError(error);
      return;
    }

    _goToHome();
  }

  Widget _buildEntrance({
    required double start,
    required double end,
    required Widget child,
    double offsetY = 24,
  }) {
    final curved = CurvedAnimation(
      parent: _entranceCtrl,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: curved,
      builder: (context, innerChild) {
        final t = curved.value;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - t) * offsetY),
            child: Transform.scale(
              scale: 0.96 + (0.04 * t),
              child: innerChild,
            ),
          ),
        );
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _AmbientLiquidBackground(animation: _ambientCtrl),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 24,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildEntrance(
                          start: 0.0,
                          end: 0.50,
                          offsetY: 18,
                          child: _LiquidGlassEmblem(animation: _ambientCtrl),
                        ),
                        const SizedBox(height: 18),
                        _buildEntrance(
                          start: 0.12,
                          end: 0.62,
                          offsetY: 16,
                          child: Column(
                            children: [
                              const Text(
                                'CineScope 🎬',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.6,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      color: Color.fromRGBO(255, 82, 82, 0.32),
                                      blurRadius: 20,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 280),
                                transitionBuilder: (child, anim) {
                                  return FadeTransition(
                                    opacity: anim,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0, 0.25),
                                        end: Offset.zero,
                                      ).animate(anim),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Text(
                                  _isRegisterMode
                                      ? 'Ստեղծեք ձեր հաշիվը'
                                      : 'Մուտք գործեք ձեր կինոաշխարհ',
                                  key: ValueKey(_isRegisterMode),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color.fromRGBO(255, 255, 255, 0.62),
                                    fontSize: 14.5,
                                    letterSpacing: 0.1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        _buildEntrance(
                          start: 0.22,
                          end: 0.85,
                          offsetY: 28,
                          child: _LiquidGlassCard(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _LiquidSegmentSwitch(
                                  isRegisterMode: _isRegisterMode,
                                  onChanged: (isReg) {
                                    setState(() => _isRegisterMode = isReg);
                                  },
                                ),
                                const SizedBox(height: 20),
                                AnimatedCrossFade(
                                  duration: const Duration(milliseconds: 340),
                                  firstCurve: Curves.easeOutCubic,
                                  secondCurve: Curves.easeOutCubic,
                                  sizeCurve: Curves.easeOutBack,
                                  crossFadeState: _isRegisterMode
                                      ? CrossFadeState.showSecond
                                      : CrossFadeState.showFirst,
                                  firstChild: const SizedBox(
                                    width: double.infinity,
                                  ),
                                  secondChild: ExcludeFocus(
                                    excluding: !_isRegisterMode,
                                    child: Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: _LiquidGlassField(
                                        controller: _nameController,
                                        focusNode: _nameFocus,
                                        hintText: 'Անուն (օր.՝ Արամ)',
                                        prefixIcon: Icons.badge_outlined,
                                        textInputAction: TextInputAction.next,
                                        onSubmitted: (_) =>
                                            _loginFocus.requestFocus(),
                                      ),
                                    ),
                                  ),
                                ),
                                _LiquidGlassField(
                                  controller: _loginController,
                                  focusNode: _loginFocus,
                                  hintText: 'Մուտքանուն կամ էլ. փոստ',
                                  prefixIcon: Icons.person_outline,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  onSubmitted: (_) =>
                                      _passwordFocus.requestFocus(),
                                ),
                                const SizedBox(height: 12),
                                _LiquidGlassField(
                                  controller: _passwordController,
                                  focusNode: _passwordFocus,
                                  hintText: 'Գաղտնաբառ',
                                  prefixIcon: Icons.lock_outline,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) => _submit(),
                                  suffixIcon: IconButton(
                                    splashRadius: 20,
                                    icon: AnimatedSwitcher(
                                      duration:
                                      const Duration(milliseconds: 220),
                                      transitionBuilder: (child, anim) =>
                                          ScaleTransition(
                                            scale: anim,
                                            child: FadeTransition(
                                              opacity: anim,
                                              child: child,
                                            ),
                                          ),
                                      child: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        key: ValueKey(_obscurePassword),
                                        color: const Color.fromRGBO(
                                            255, 255, 255, 0.58),
                                        size: 21,
                                      ),
                                    ),
                                    onPressed: () {
                                      HapticFeedback.selectionClick();
                                      setState(() => _obscurePassword =
                                      !_obscurePassword);
                                    },
                                  ),
                                ),
                                const SizedBox(height: 22),
                                _LiquidGlassButton(
                                  label: _isSubmitting
                                      ? 'Սպասեք...'
                                      : (_isRegisterMode
                                          ? 'Գրանցվել'
                                          : 'Մուտք գործել'),
                                  shimmerAnimation: _ambientCtrl,
                                  onPressed: () {
                                    _submit();
                                  },
                                ),
                                const SizedBox(height: 12),
                                _LiquidGuestButton(
                                  label: 'Շարունակել որպես հյուր',
                                  onPressed: () async {
                                    if (_isSubmitting) return;
                                    HapticFeedback.selectionClick();
                                    setState(() => _isSubmitting = true);
                                    await appState.loginAsGuest();
                                    if (!mounted) return;
                                    setState(() => _isSubmitting = false);
                                    _goToHome();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmbientLiquidBackground extends StatelessWidget {
  final Animation<double> animation;

  const _AmbientLiquidBackground({required this.animation});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          return CustomPaint(
            painter: _AmbientLiquidPainter(animation.value),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
  }
}

class _AmbientLiquidPainter extends CustomPainter {
  final double progress;

  _AmbientLiquidPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final basePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF281116),
          Color(0xFF121212),
          Color(0xFF0E141E),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, basePaint);

    final double t = progress * 2 * math.pi;
    final double minDim = math.min(size.width, size.height);

    _drawOrb(
      canvas,
      Offset(
        size.width * (0.20 + 0.14 * math.sin(t)),
        size.height * (0.22 + 0.09 * math.cos(t)),
      ),
      minDim * 0.62,
      const Color.fromRGBO(255, 82, 82, 0.28),
    );

    _drawOrb(
      canvas,
      Offset(
        size.width * (0.82 + 0.12 * math.cos(t * 0.9)),
        size.height * (0.58 + 0.13 * math.sin(t * 1.1)),
      ),
      minDim * 0.70,
      const Color.fromRGBO(165, 24, 54, 0.30),
    );

    _drawOrb(
      canvas,
      Offset(
        size.width * (0.26 + 0.16 * math.cos(t + 1.4)),
        size.height * (0.82 + 0.08 * math.sin(t)),
      ),
      minDim * 0.68,
      const Color.fromRGBO(28, 70, 132, 0.30),
    );

    _drawOrb(
      canvas,
      Offset(
        size.width * (0.52 + 0.16 * math.sin(t * 2)),
        size.height * (0.48 + 0.10 * math.cos(t * 1.5)),
      ),
      minDim * 0.48,
      const Color.fromRGBO(255, 108, 96, 0.15),
    );

    final vignettePaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment.center,
        radius: 0.95,
        colors: [
          Color.fromRGBO(0, 0, 0, 0.0),
          Color.fromRGBO(0, 0, 0, 0.36),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, vignettePaint);
  }

  void _drawOrb(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color,
          const Color.fromRGBO(0, 0, 0, 0.0),
        ],
        stops: const [0.0, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _AmbientLiquidPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _LiquidGlassEmblem extends StatelessWidget {
  final Animation<double> animation;

  const _LiquidGlassEmblem({required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final double t = animation.value * 2 * math.pi;
        final double floatY = math.sin(t * 2) * 4.5;
        final double pulse = 0.5 + 0.5 * math.sin(t * 2);

        return Transform.translate(
          offset: Offset(0, floatY),
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color.fromRGBO(255, 82, 82, 0.24 + pulse * 0.16),
                  blurRadius: 28 + pulse * 14,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: ClipOval(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color.fromRGBO(255, 110, 110, 0.30),
                            Color.fromRGBO(255, 82, 82, 0.14),
                            Color.fromRGBO(18, 12, 16, 0.38),
                          ],
                        ),
                        border: Border.all(
                          color: const Color.fromRGBO(255, 255, 255, 0.32),
                          width: 1.3,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 16,
                      right: 16,
                      height: 30,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color.fromRGBO(255, 255, 255, 0.42),
                              Color.fromRGBO(255, 255, 255, 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    child!,
                  ],
                ),
              ),
            ),
          ),
        );
      },
      child: const Icon(
        Icons.movie_creation_rounded,
        size: 46,
        color: Colors.redAccent,
        shadows: [
          Shadow(
            color: Color.fromRGBO(255, 82, 82, 0.65),
            blurRadius: 16,
          ),
        ],
      ),
    );
  }
}

class _LiquidGlassCard extends StatelessWidget {
  final Widget child;

  const _LiquidGlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    const double radius = 30.0;
    final borderRadius = BorderRadius.circular(radius);

    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.45),
            blurRadius: 42,
            offset: Offset(0, 20),
          ),
          BoxShadow(
            color: Color.fromRGBO(255, 82, 82, 0.08),
            blurRadius: 32,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: CustomPaint(
            foregroundPainter: const _GlassRimPainter(
              radius: radius,
              strokeWidth: 1.35,
              highlightAlpha: 0.36,
              accentAlpha: 0.24,
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.fromRGBO(255, 255, 255, 0.13),
                    Color.fromRGBO(255, 255, 255, 0.05),
                    Color.fromRGBO(255, 82, 82, 0.05),
                    Color.fromRGBO(0, 0, 0, 0.16),
                  ],
                  stops: [0.0, 0.35, 0.72, 1.0],
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassRimPainter extends CustomPainter {
  final double radius;
  final double strokeWidth;
  final double highlightAlpha;
  final double accentAlpha;

  const _GlassRimPainter({
    required this.radius,
    this.strokeWidth = 1.2,
    this.highlightAlpha = 0.35,
    this.accentAlpha = 0.22,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final outer = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth / 2),
      Radius.circular(radius),
    );

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.fromRGBO(255, 255, 255, highlightAlpha),
          const Color.fromRGBO(255, 255, 255, 0.08),
          const Color.fromRGBO(255, 255, 255, 0.05),
          Color.fromRGBO(255, 82, 82, accentAlpha),
        ],
        stops: const [0.0, 0.32, 0.68, 1.0],
      ).createShader(rect);
    canvas.drawRRect(outer, borderPaint);

    final inner = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth + 0.8),
      Radius.circular(radius - 1),
    );
    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.center,
        colors: [
          Color.fromRGBO(255, 255, 255, 0.22),
          Color.fromRGBO(255, 255, 255, 0.0),
        ],
      ).createShader(rect);
    canvas.drawRRect(inner, innerPaint);
  }

  @override
  bool shouldRepaint(covariant _GlassRimPainter oldDelegate) =>
      oldDelegate.radius != radius ||
          oldDelegate.strokeWidth != strokeWidth ||
          oldDelegate.highlightAlpha != highlightAlpha ||
          oldDelegate.accentAlpha != accentAlpha;
}

class _LiquidSegmentSwitch extends StatefulWidget {
  final bool isRegisterMode;
  final ValueChanged<bool> onChanged;

  const _LiquidSegmentSwitch({
    required this.isRegisterMode,
    required this.onChanged,
  });

  @override
  State<_LiquidSegmentSwitch> createState() => _LiquidSegmentSwitchState();
}

class _LiquidSegmentSwitchState extends State<_LiquidSegmentSwitch>
    with TickerProviderStateMixin {
  static const SpringDescription _liquidSpring = SpringDescription(
    mass: 1.0,
    stiffness: 280.0,
    damping: 20.0,
  );

  late final AnimationController _posCtrl;
  late final AnimationController _pressCtrl;

  bool _isDragging = false;
  double _dragSpeed = 0.0;
  int _lastHapticSide = 0;
  bool _targetIsRegister = false;

  @override
  void initState() {
    super.initState();
    _targetIsRegister = widget.isRegisterMode;
    _lastHapticSide = widget.isRegisterMode ? 1 : 0;

    _posCtrl = AnimationController.unbounded(
      vsync: this,
      value: widget.isRegisterMode ? 1.0 : 0.0,
    );
    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
      reverseDuration: const Duration(milliseconds: 280),
    );
  }

  @override
  void didUpdateWidget(covariant _LiquidSegmentSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isRegisterMode != widget.isRegisterMode &&
        !_isDragging &&
        _targetIsRegister != widget.isRegisterMode) {
      _animateTo(widget.isRegisterMode, notify: false);
    }
  }

  @override
  void dispose() {
    _posCtrl.dispose();
    _pressCtrl.dispose();
    super.dispose();
  }

  void _animateTo(
      bool toRegister, {
        double normalizedVelocity = 0.0,
        bool notify = true,
      }) {
    final bool needsHaptic = notify && ((toRegister ? 1 : 0) != _lastHapticSide);
    _targetIsRegister = toRegister;
    _lastHapticSide = toRegister ? 1 : 0;

    if (needsHaptic) {
      HapticFeedback.selectionClick();
    }
    if (notify && widget.isRegisterMode != toRegister) {
      widget.onChanged(toRegister);
    }

    final double target = toRegister ? 1.0 : 0.0;
    _posCtrl.animateWith(
      SpringSimulation(
        _liquidSpring,
        _posCtrl.value,
        target,
        normalizedVelocity.clamp(-6.0, 6.0),
      ),
    );
  }

  void _finishDrag({double velocityPx = 0.0, required double tabWidth}) {
    final bool goRight;
    if (velocityPx > 260) {
      goRight = true;
    } else if (velocityPx < -260) {
      goRight = false;
    } else {
      goRight = _posCtrl.value >= 0.5;
    }

    setState(() {
      _isDragging = false;
      _dragSpeed = 0.0;
    });
    _pressCtrl.reverse();
    _animateTo(goRight, normalizedVelocity: velocityPx / tabWidth);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(0, 0, 0, 0.36),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: const Color.fromRGBO(255, 255, 255, 0.11),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.25),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double innerWidth = constraints.maxWidth;
            final double tabWidth = innerWidth / 2;

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => _pressCtrl.forward(),
              onTapUp: (details) {
                if (!_isDragging) {
                  _pressCtrl.reverse();
                  final bool tapRight = details.localPosition.dx >= tabWidth;
                  _animateTo(tapRight);
                }
              },
              onTapCancel: () {
                if (!_isDragging) _pressCtrl.reverse();
              },
              onHorizontalDragStart: (_) {
                _isDragging = true;
                _dragSpeed = 0.0;
                _lastHapticSide = _posCtrl.value >= 0.5 ? 1 : 0;
                _pressCtrl.forward();
              },
              onHorizontalDragUpdate: (details) {
                final double delta = details.primaryDelta ?? details.delta.dx;
                final double rawNext = _posCtrl.value + (delta / tabWidth);

                double nextValue;
                if (rawNext < 0.0) {
                  final base = _posCtrl.value < 0.0 ? _posCtrl.value : 0.0;
                  nextValue = (base + (delta / tabWidth) * 0.24)
                      .clamp(-0.22, 0.0);
                } else if (rawNext > 1.0) {
                  final base = _posCtrl.value > 1.0 ? _posCtrl.value : 1.0;
                  nextValue = (base + (delta / tabWidth) * 0.24)
                      .clamp(1.0, 1.22);
                } else {
                  nextValue = rawNext;
                }

                _posCtrl.value = nextValue;
                final double instantSpeed =
                (delta.abs() * 52.0).clamp(0.0, 1400.0);
                _dragSpeed = (_dragSpeed * 0.55) + (instantSpeed * 0.45);

                final int currentSide = nextValue >= 0.5 ? 1 : 0;
                if (currentSide != _lastHapticSide) {
                  _lastHapticSide = currentSide;
                  HapticFeedback.selectionClick();
                }
              },
              onHorizontalDragEnd: (details) => _finishDrag(
                velocityPx: details.velocity.pixelsPerSecond.dx,
                tabWidth: tabWidth,
              ),
              onHorizontalDragCancel: () => _finishDrag(tabWidth: tabWidth),
              child: AnimatedBuilder(
                animation: Listenable.merge([_posCtrl, _pressCtrl]),
                builder: (context, _) {
                  final double progress = _posCtrl.value;
                  final double clamped = progress.clamp(0.0, 1.0);
                  final double overscroll = progress - clamped;
                  final double press = _pressCtrl.value;

                  final double motionStretch =
                  (_posCtrl.velocity.abs() * 5.5 + _dragSpeed * 0.017)
                      .clamp(0.0, 26.0);
                  final double pressSwell = press * 7.0;
                  final double widthBoost = motionStretch + pressSwell;
                  final double wallSquish = overscroll.abs() * 14.0;

                  final double pillWidth = (tabWidth + widthBoost - wallSquish)
                      .clamp(tabWidth * 0.72, innerWidth);
                  final double maxLeft =
                  (innerWidth - pillWidth).clamp(0.0, innerWidth);

                  final double pillLeft;
                  if (overscroll < 0) {
                    pillLeft = 0.0;
                  } else if (overscroll > 0) {
                    pillLeft = maxLeft;
                  } else {
                    pillLeft = (clamped * maxLeft).clamp(0.0, maxLeft);
                  }

                  final double scaleX = 1.0 + press * 0.02;
                  final double scaleY =
                  (1.0 - (widthBoost * 0.004) + (wallSquish * 0.006))
                      .clamp(0.86, 1.08);

                  final Color loginColor = Color.lerp(
                    Colors.white,
                    const Color.fromRGBO(255, 255, 255, 0.58),
                    clamped,
                  )!;
                  final Color regColor = Color.lerp(
                    const Color.fromRGBO(255, 255, 255, 0.58),
                    Colors.white,
                    clamped,
                  )!;

                  return Stack(
                    children: [
                      Positioned(
                        left: pillLeft,
                        top: 0,
                        bottom: 0,
                        width: pillWidth,
                        child: Transform.scale(
                          scaleX: scaleX,
                          scaleY: scaleY,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFFFF6E6E),
                                  Colors.redAccent,
                                  Color(0xFFD32F2F),
                                ],
                              ),
                              border: Border.all(
                                color:
                                const Color.fromRGBO(255, 255, 255, 0.34),
                                width: 1.0,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color.fromRGBO(255, 82, 82, 0.45),
                                  blurRadius: 14,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                Align(
                                  alignment:
                                  Alignment(-0.5 + clamped * 1.0, -1.0),
                                  child: FractionallySizedBox(
                                    widthFactor: 0.78,
                                    heightFactor: 0.50,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(22),
                                        gradient: const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Color.fromRGBO(255, 255, 255, 0.36),
                                            Color.fromRGBO(255, 255, 255, 0.0),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Center(
                              child: Transform.scale(
                                scale: 1.0 + (1.0 - clamped) * 0.04,
                                child: Text(
                                  'Մուտք',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5,
                                    color: loginColor,
                                    shadows: const [
                                      Shadow(
                                        color: Color.fromRGBO(0, 0, 0, 0.25),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Transform.scale(
                                scale: 1.0 + clamped * 0.04,
                                child: Text(
                                  'Գրանցում',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5,
                                    color: regColor,
                                    shadows: const [
                                      Shadow(
                                        color: Color.fromRGBO(0, 0, 0, 0.25),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LiquidGlassField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final IconData prefixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  const _LiquidGlassField({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.prefixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.suffixIcon,
    this.textInputAction,
    this.onSubmitted,
  });

  @override
  State<_LiquidGlassField> createState() => _LiquidGlassFieldState();
}

class _LiquidGlassFieldState extends State<_LiquidGlassField> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focused = widget.focusNode.hasFocus;
    widget.focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant _LiquidGlassField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_handleFocusChange);
      _focused = widget.focusNode.hasFocus;
      widget.focusNode.addListener(_handleFocusChange);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_handleFocusChange);
    super.dispose();
  }

  void _handleFocusChange() {
    if (mounted) {
      setState(() => _focused = widget.focusNode.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: _focused
            ? const Color.fromRGBO(36, 14, 19, 0.62)
            : const Color.fromRGBO(0, 0, 0, 0.34),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _focused
              ? const Color.fromRGBO(255, 82, 82, 0.72)
              : const Color.fromRGBO(255, 255, 255, 0.11),
          width: _focused ? 1.3 : 1.0,
        ),
        boxShadow: _focused
            ? const [
          BoxShadow(
            color: Color.fromRGBO(255, 82, 82, 0.22),
            blurRadius: 18,
            spreadRadius: 1,
          ),
        ]
            : const [],
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        obscureText: widget.obscureText,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        onSubmitted: widget.onSubmitted,
        cursorColor: Colors.redAccent,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: const TextStyle(
            color: Color.fromRGBO(255, 255, 255, 0.38),
            fontSize: 14.5,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 14, right: 10),
            child: AnimatedScale(
              duration: const Duration(milliseconds: 200),
              scale: _focused ? 1.12 : 1.0,
              child: Icon(
                widget.prefixIcon,
                size: 21,
                color: _focused
                    ? Colors.redAccent
                    : const Color.fromRGBO(255, 82, 82, 0.78),
              ),
            ),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 44),
          suffixIcon: widget.suffixIcon,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }
}

class _LiquidGlassButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final Animation<double> shimmerAnimation;

  const _LiquidGlassButton({
    required this.label,
    required this.onPressed,
    required this.shimmerAnimation,
  });

  @override
  State<_LiquidGlassButton> createState() => _LiquidGlassButtonState();
}

class _LiquidGlassButtonState extends State<_LiquidGlassButton>
    with TickerProviderStateMixin {
  static const SpringDescription _snapSpring = SpringDescription(
    mass: 1.0,
    stiffness: 260.0,
    damping: 16.0,
  );

  late final AnimationController _pressCtrl;
  late final AnimationController _springCtrl;

  bool _isDragging = false;
  bool _usingSpring = false;
  Offset _rawDrag = Offset.zero;
  Offset _currentOffset = Offset.zero;
  Offset _releaseOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 130),
      reverseDuration: const Duration(milliseconds: 250),
    );
    _springCtrl = AnimationController.unbounded(vsync: this);
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    _springCtrl.dispose();
    super.dispose();
  }

  double _rubber(double value, double maxPull, double damping) {
    return maxPull * (value / (value.abs() + damping));
  }

  void _releaseSpring({required bool triggerTap}) {
    final bool shouldSubmit = triggerTap && _rawDrag.distance < 105.0;
    _isDragging = false;
    _pressCtrl.reverse();
    _releaseOffset = _currentOffset;
    _rawDrag = Offset.zero;
    _usingSpring = true;
    _springCtrl.value = 0.0;
    _springCtrl.animateWith(SpringSimulation(_snapSpring, 0.0, 1.0, 0.0));

    if (shouldSubmit) {
      widget.onPressed();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        _pressCtrl.forward();
      },
      onTapUp: (_) {
        if (!_isDragging) {
          _pressCtrl.reverse();
          widget.onPressed();
        }
      },
      onTapCancel: () {
        if (!_isDragging) _pressCtrl.reverse();
      },
      onPanStart: (_) {
        _isDragging = true;
        if (_usingSpring) {
          _currentOffset = Offset.lerp(
            _releaseOffset,
            Offset.zero,
            _springCtrl.value,
          ) ??
              Offset.zero;
          _springCtrl.stop();
          _usingSpring = false;
        }
        _rawDrag = Offset.zero;
        _pressCtrl.forward();
      },
      onPanUpdate: (details) {
        _rawDrag += details.delta;
        setState(() {
          _currentOffset = Offset(
            _rubber(_rawDrag.dx, 18.0, 52.0),
            _rubber(_rawDrag.dy, 11.0, 42.0),
          );
        });
      },
      onPanEnd: (_) => _releaseSpring(triggerTap: true),
      onPanCancel: () => _releaseSpring(triggerTap: false),
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _pressCtrl,
          _springCtrl,
          widget.shimmerAnimation,
        ]),
        builder: (context, _) {
          final Offset offset = _usingSpring
              ? (Offset.lerp(
            _releaseOffset,
            Offset.zero,
            _springCtrl.value,
          ) ??
              Offset.zero)
              : _currentOffset;
          final double press = _pressCtrl.value;
          final double pullX = (offset.dx.abs() / 18.0).clamp(0.0, 1.0);
          final double pullY = (offset.dy.abs() / 11.0).clamp(0.0, 1.0);

          final double scaleX = 1.0 + pullX * 0.055 - press * 0.025;
          final double scaleY = 1.0 + pullY * 0.075 - press * 0.035;

          final double wave = (widget.shimmerAnimation.value * 3.0) % 1.0;
          final double sheenX = -1.8 + wave * 3.6;

          return Transform.translate(
            offset: offset,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.diagonal3Values(scaleX, scaleY, 1.0),
              child: Container(
                width: double.infinity,
                height: 54,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Color.fromRGBO(255, 82, 82, 0.42 + press * 0.22),
                      blurRadius: 22 + press * 10,
                      offset: Offset(offset.dx * 0.25, 8 + offset.dy * 0.2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFFF6E6E),
                              Colors.redAccent,
                              Color(0xFFD32F2F),
                            ],
                          ),
                          border: Border.all(
                            color: Color.fromRGBO(
                              255,
                              255,
                              255,
                              0.32 + press * 0.22,
                            ),
                            width: 1.2,
                          ),
                        ),
                      ),
                      const Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 24,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color.fromRGBO(255, 255, 255, 0.34),
                                Color.fromRGBO(255, 255, 255, 0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                      IgnorePointer(
                        child: FractionallySizedBox(
                          widthFactor: 1.0,
                          heightFactor: 1.0,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment(sheenX - 0.5, -1.0),
                                end: Alignment(sheenX + 0.5, 1.0),
                                colors: const [
                                  Color.fromRGBO(255, 255, 255, 0.0),
                                  Color.fromRGBO(255, 255, 255, 0.20),
                                  Color.fromRGBO(255, 255, 255, 0.0),
                                ],
                                stops: const [0.0, 0.5, 1.0],
                              ),
                            ),
                          ),
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: ScaleTransition(
                            scale: Tween<double>(begin: 0.92, end: 1.0)
                                .animate(anim),
                            child: child,
                          ),
                        ),
                        child: Text(
                          widget.label,
                          key: ValueKey(widget.label),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                            shadows: [
                              Shadow(
                                color: Color.fromRGBO(0, 0, 0, 0.22),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LiquidGuestButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;

  const _LiquidGuestButton({
    required this.label,
    required this.onPressed,
  });

  @override
  State<_LiquidGuestButton> createState() => _LiquidGuestButtonState();
}

class _LiquidGuestButtonState extends State<_LiquidGuestButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        scale: _pressed ? 0.96 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: _pressed
                ? const Color.fromRGBO(255, 255, 255, 0.12)
                : const Color.fromRGBO(255, 255, 255, 0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _pressed
                  ? const Color.fromRGBO(255, 255, 255, 0.22)
                  : const Color.fromRGBO(255, 255, 255, 0.10),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: const TextStyle(
                  color: Color.fromRGBO(255, 255, 255, 0.78),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 6),
              AnimatedSlide(
                duration: const Duration(milliseconds: 160),
                offset: Offset(_pressed ? 0.25 : 0.0, 0.0),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: Color.fromRGBO(255, 255, 255, 0.78),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
