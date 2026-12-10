import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:vertical_living/theme/app_colors.dart';

// ── Uses your real app icon ────────────────────────────────────────────────
// Add the icon PNG (the bird mark on the blue tile) to your project and
// register it in pubspec.yaml:
//
//   flutter:
//     assets:
//       - assets/images/app_icon.png
//
// Your icon already has its rounded blue background baked into the PNG, so
// this just clips its corners to match rather than wrapping it in another
// colored tile. If your actual asset is transparent-background art instead,
// tell me and I'll wrap it in a matching tile container.
const String _kAppIconAsset = 'assets/icons/app_icon.png';

class SplashScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const SplashScreen({super.key, required this.onComplete});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _iconController;
  late final Animation<double> _iconScale;
  late final Animation<double> _iconFade;

  late final AnimationController _glowController;
  late final AnimationController _blobController;
  late final AnimationController _wordmarkController;

  bool _fadingOut = false;

  static const _appName = 'Vertical Living';
  static const _holdDuration = Duration(milliseconds: 700);

  @override
  void initState() {
    super.initState();

    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _iconScale = CurvedAnimation(
      parent: _iconController,
      curve: Curves.elasticOut,
    );
    _iconFade = CurvedAnimation(
      parent: _iconController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _blobController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _wordmarkController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 350 + _appName.length * 45),
    );

    _iconController.forward();
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) _wordmarkController.forward();
    });

    _run();
  }

  Future<void> _run() async {
    await Future.delayed(const Duration(milliseconds: 900) + _holdDuration);
    if (!mounted) return;
    setState(() => _fadingOut = true);
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    widget.onComplete();
  }

  @override
  void dispose() {
    _iconController.dispose();
    _glowController.dispose();
    _blobController.dispose();
    _wordmarkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _fadingOut ? 0 : 1,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: const BoxDecoration(gradient: AppColors.gradient),
            ),

            // Slow-drifting blurred blobs for a "living" background
            AnimatedBuilder(
              animation: _blobController,
              builder: (context, _) {
                final t = _blobController.value * 2 * math.pi;
                return ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
                  child: Stack(
                    children: [
                      _blob(
                        alignment: Alignment(
                          0.6 * math.cos(t),
                          0.7 * math.sin(t),
                        ),
                        size: 220,
                        color: Colors.white.withOpacity(0.10),
                      ),
                      _blob(
                        alignment: Alignment(
                          -0.7 * math.cos(t * 0.8),
                          -0.5 * math.sin(t * 1.1),
                        ),
                        size: 260,
                        color: const Color(0xFF3C3489).withOpacity(0.35),
                      ),
                    ],
                  ),
                );
              },
            ),

            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        _iconController,
                        _glowController,
                      ]),
                      builder: (context, child) {
                        final glow = 0.35 + (_glowController.value * 0.25);
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 120 + (_glowController.value * 18),
                              height: 120 + (_glowController.value * 18),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(glow * 0.3),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.white.withOpacity(glow * 0.4),
                                    blurRadius: 40,
                                    spreadRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                            Opacity(
                              opacity: _iconFade.value.clamp(0.0, 1.0),
                              child: Transform.scale(
                                scale: _iconScale.value,
                                child: child,
                              ),
                            ),
                          ],
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          width: 104,
                          height: 104,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.20),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Image.asset(
                            _kAppIconAsset,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stack) {
                              // Fallback until the real asset path resolves.
                              return Container(
                                color: AppColors.accentBlue,
                                child: const Icon(
                                  Icons.apartment_rounded,
                                  color: Colors.white,
                                  size: 48,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  _StaggeredWordmark(
                    text: _appName,
                    controller: _wordmarkController,
                  ),
                ],
              ),
            ),

            Positioned(
              left: 0,
              right: 0,
              bottom: 56,
              child: Center(
                child: AnimatedBuilder(
                  animation: _glowController,
                  builder: (context, _) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(3, (i) {
                        final phase =
                            (_glowController.value + (i * 0.33)) % 1.0;
                        final scale = 0.6 + (0.4 * _bell(phase));
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Transform.scale(
                            scale: scale,
                            child: Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.85),
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _blob({
    required Alignment alignment,
    required double size,
    required Color color,
  }) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }

  // Small bell curve peaking at phase 0.5, for the loading-dot pulse.
  double _bell(double phase) {
    final d = (phase - 0.5).abs();
    return (1 - (d * 2)).clamp(0.0, 1.0);
  }
}

// ── Wordmark that reveals letter by letter ────────────────────────────────
class _StaggeredWordmark extends StatelessWidget {
  final String text;
  final AnimationController controller;

  const _StaggeredWordmark({required this.text, required this.controller});

  @override
  Widget build(BuildContext context) {
    final letters = text.split('');
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(letters.length, (i) {
            final start = i / letters.length;
            final end = (i + 1) / letters.length;
            final t = Interval(
              start,
              end,
              curve: Curves.easeOut,
            ).transform(controller.value).clamp(0.0, 1.0);
            return Opacity(
              opacity: t,
              child: Transform.translate(
                offset: Offset(0, (1 - t) * 8),
                child: Text(
                  letters[i],
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
