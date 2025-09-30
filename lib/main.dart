import 'package:flutter/material.dart';
import 'package:flutter_project/register.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:math';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
        theme: ThemeData(
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor:  Color(0xFF00F0FF),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _swipeUp = false;

  void _onSwipeUp() {
    setState(() {
      _swipeUp = true;
    });
  }

  void _onSwipeEnd() {
    setState(() {
      _swipeUp = false;
    });
  }

  void _navigateToNextPage(BuildContext context) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) => const RegisterPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0, 1);
          const end = Offset.zero;
          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: Curves.easeInOut));
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: (details) {
        if (details.primaryDelta != null && details.primaryDelta! < -2) {
          _onSwipeUp();
        }
      },
      onVerticalDragEnd: (details) {
        _onSwipeEnd();
        if (details.primaryVelocity != null &&
            details.primaryVelocity! < -100) {
          _navigateToNextPage(context);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0B1320),
        body: Stack(
          children: [
            // Top-right Vector icon
            Positioned(
              top: 60,
              left: 370,
              child: Image.asset(
                'assets/images/Vector.png',
                width: 23,
                height: 23,
                color: Colors.white,
              ),
            ),

            // "Welcome to" text
            const Positioned(
              top: 108,
              left: 159,
              child: SizedBox(
                width: 113,
                height: 24,
                child: Text(
                  'Welcome to',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 19,
                    height: 1.0,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            // "Egety Trust:" text
            const Positioned(
              top: 144,
              left: 159,
              child: SizedBox(
                width: 120,
                height: 24,
                child: Text(
                  'Egety Trust:',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 20,
                    height: 1.0,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            // Description
            const Positioned(
              top: 225,
              left: 1,
              child: SizedBox(
                width: 425,
                height: 72,
                child: Text(
                  'Step into a dynamic realm powered by decentralization, '
                  'where true data ownership and assets belong to you.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 20,
                    height: 1.0,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            // Bottom-right rectangle
            Positioned(
              bottom: 0,
              right: 0,
              child: Image.asset(
                "assets/images/Rectangle.png",
                width: 180,
                fit: BoxFit.contain,
              ),
            ),

            // Central image
            Positioned(
              top: 318,
              left: 138,
              child: SizedBox(
                width: 153,
                height: 200,
                child: Image.asset(
                  'assets/images/Unlocked animstion.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // Swipe Up text
            const Positioned(
              top: 530,
              left: 158,
              child: SizedBox(
                width: 116,
                height: 48,
                child: Text(
                  'Swipe Up To Continue',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 19,
                    height: 1.0,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            // Glowing vertical arrow
            Positioned(
              top: 600,
              left: 180,
              child: GlowingVerticalOvalArrow(
                arrowAsset: "assets/images/ArrowUp.svg",
                swipeUp: _swipeUp,
              ),
            ),

            // Animated SVG Pointer
            SwipeUpDownAnimatedSvg(
              assetPath: "assets/images/Pointer.svg",
              startX: 254,
              startY: 761.84,
              endY: 661.84,
              width: 33.6,
              height: 50,
              durationMilliseconds: 1500,
            ),
          ],
        ),
      ),
    );
  }
}

// Animated SVG Pointer
class SwipeUpDownAnimatedSvg extends StatefulWidget {
  final String assetPath;
  final double width;
  final double height;
  final double startX;
  final double startY;
  final double endY;
  final int durationMilliseconds;

  const SwipeUpDownAnimatedSvg({
    super.key,
    required this.assetPath,
    required this.startX,
    required this.startY,
    required this.endY,
    this.width = 33.6,
    this.height = 50,
    this.durationMilliseconds = 100,
  });

  @override
  State<SwipeUpDownAnimatedSvg> createState() => _SwipeUpDownAnimatedSvgState();
}

class _SwipeUpDownAnimatedSvgState extends State<SwipeUpDownAnimatedSvg>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _positionAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: Duration(milliseconds: widget.durationMilliseconds),
      vsync: this,
    )..repeat();

    _positionAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: widget.startY,
          end: widget.endY,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(widget.endY), weight: 20),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: widget.endY,
          end: widget.startY,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 40,
      ),
    ]).animate(_controller);

    _rotationAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0,
          end: 40 * pi / 180,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(40 * pi / 180),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 40 * pi / 180,
          end: 0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 40,
      ),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned(
          top: _positionAnimation.value,
          left: widget.startX,
          child: Transform.rotate(
            angle: _rotationAnimation.value,
            child: SvgPicture.asset(
              widget.assetPath,
              width: widget.width,
              height: widget.height,
              fit: BoxFit.contain,
            ),
          ),
        );
      },
    );
  }
}

// Glowing Vertical Oval Arrow
class GlowingVerticalOvalArrow extends StatefulWidget {
  final String arrowAsset;
  final bool swipeUp;

  const GlowingVerticalOvalArrow({
    super.key,
    required this.arrowAsset,
    this.swipeUp = false,
  });

  @override
  State<GlowingVerticalOvalArrow> createState() =>
      _GlowingVerticalOvalArrowState();
}

class _GlowingVerticalOvalArrowState extends State<GlowingVerticalOvalArrow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _arrowAnimation;
  late Animation<double> _glowIntensity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _arrowAnimation = Tween<double>(
      begin: 110,
      end: 130,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _glowIntensity = Tween<double>(
      begin: 0.3,
      end: 0.7,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        bool movingUp = _controller.value < 0.5;

        // Gradient background when swiped
        final gradient = widget.swipeUp
            ? const LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Color(0xFF00FEFF), Color(0xFF0B1320)],
              )
            : null;

        final arrowTop = widget.swipeUp ? 20.0 : _arrowAnimation.value;
        final arrowColor = widget.swipeUp ? Colors.white : null;

        return Container(
          width: 65,
          height: 179,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(34),
            gradient: gradient,
            color: widget.swipeUp ? null : const Color(0xFF0B1320),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00F0FF).withOpacity(
                  movingUp ? _glowIntensity.value : 0.15,
                ), // subtle glow
                offset: movingUp ? const Offset(0, -2) : const Offset(0, 2),
                blurRadius: 4,
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: arrowTop,
                left: (65 - 20) / 2,
                child: SvgPicture.asset(
                  widget.arrowAsset,
                  width: 20,
                  height: 20,
                  color: arrowColor,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
