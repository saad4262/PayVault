import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:payvault/controller/splash_controller.dart';

class SplashController extends GetxController
    with GetSingleTickerProviderStateMixin {
  AnimationController? _animationController;
  Animation<double>? _cardSlideAnimation;
  Animation<double>? _cardRotateAnimation;
  Animation<double>? _cardScaleAnimation;
  Animation<double>? _textFadeAnimation;
  Animation<double>? _particleAnimation;
  Animation<double>? _cardBounceAnimation;

  // Getters with null safety
  AnimationController get animationController => _animationController!;
  Animation<double> get cardSlideAnimation => _cardSlideAnimation!;
  Animation<double> get cardRotateAnimation => _cardRotateAnimation!;
  Animation<double> get cardScaleAnimation => _cardScaleAnimation!;
  Animation<double> get textFadeAnimation => _textFadeAnimation!;
  Animation<double> get particleAnimation => _particleAnimation!;
  Animation<double> get cardBounceAnimation => _cardBounceAnimation!;

  final RxBool showPaymentText = false.obs;
  final RxBool showCard = false.obs;
  final RxDouble backgroundOpacity = 0.0.obs;
  final RxBool animationStarted = false.obs;
  final RxBool isInitialized = false.obs;

  @override
  void onInit() {
    super.onInit();
    _safeInitialize();
    Future.delayed(Duration(seconds: 7), () {
      if (Get.currentRoute == '/splash') {
        Get.offNamed('/home'); // Navigate to VisaCardScreen
      }
    });
  }

  void _safeInitialize() async {
    try {
      _resetState();
      await _initializeAnimations();
      _startSplashSequence();
    } catch (e) {
      print('Error initializing splash controller: $e');
      // Retry initialization after a delay
      Future.delayed(const Duration(milliseconds: 100), () {
        if (!isInitialized.value) {
          _safeInitialize();
        }
      });
    }
  }

  void _resetState() {
    showPaymentText.value = false;
    showCard.value = false;
    backgroundOpacity.value = 0.0;
    animationStarted.value = false;
    isInitialized.value = false;
  }

  Future<void> _initializeAnimations() async {
    try {
      // Dispose existing controller if it exists
      if (_animationController != null) {
        if (_animationController!.isAnimating) {
          _animationController!.stop();
        }
        _animationController!.dispose();
      }

      // Create new animation controller
      _animationController = AnimationController(
        duration: const Duration(milliseconds: 4000),
        vsync: this,
      );

      // Initialize all animations
      _cardSlideAnimation = Tween<double>(begin: -1.2, end: 0.0).animate(
        CurvedAnimation(
          parent: _animationController!,
          curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
        ),
      );

      _cardBounceAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController!,
          curve: const Interval(0.5, 0.65, curve: Curves.elasticOut),
        ),
      );

      _cardRotateAnimation = Tween<double>(begin: 0.0, end: 2 * pi).animate(
        CurvedAnimation(
          parent: _animationController!,
          curve: const Interval(0.65, 0.85, curve: Curves.easeInOutCubic),
        ),
      );

      _cardScaleAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController!,
          curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
        ),
      );

      _textFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController!,
          curve: const Interval(0.85, 1.0, curve: Curves.easeInOut),
        ),
      );

      _particleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _animationController!, curve: Curves.linear),
      );

      // Add listeners
      _animationController!.addListener(() {
        // Only log if debugging is needed
        // print('Animation Value: ${_animationController!.value}');
      });

      _animationController!.addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          showPaymentText.value = true;
        }
      });

      isInitialized.value = true;
      print('Animation controller initialized successfully');
    } catch (e) {
      print('Error initializing animations: $e');
      isInitialized.value = false;
      rethrow;
    }
  }

  void _startSplashSequence() async {
    try {
      if (!isInitialized.value || _animationController == null) {
        print('Controller not initialized, skipping animation');
        return;
      }

      print('Starting splash sequence...');

      // Reset animation to beginning
      _animationController!.reset();

      // Start background fade
      backgroundOpacity.value = 1.0;

      // Small delay then show card
      await Future.delayed(const Duration(milliseconds: 500));

      if (!isInitialized.value) return; // Check if still valid

      showCard.value = true;
      animationStarted.value = true;

      // Start the main animation
      await _animationController!.forward();

      if (!isInitialized.value) return; // Check if still valid

      // Wait then navigate
      await Future.delayed(const Duration(milliseconds: 2000));

      if (Get.currentRoute == '/splash') {
        Get.offNamed('/home');
      }
    } catch (e) {
      print('Error in splash sequence: $e');
    }
  }

  void restartAnimation() {
    if (!isInitialized.value) {
      _safeInitialize();
      return;
    }

    try {
      print('Restarting animation...');
      _resetState();
      _animationController?.reset();
      _startSplashSequence();
    } catch (e) {
      print('Error restarting animation: $e');
      _safeInitialize();
    }
  }

  @override
  void onClose() {
    try {
      if (_animationController != null) {
        if (_animationController!.isAnimating) {
          _animationController!.stop();
        }
        _animationController!.dispose();
      }
    } catch (e) {
      print('Error disposing animation controller: $e');
    }
    super.onClose();
  }
}

class EnhancedParticlePainter extends CustomPainter {
  final double animationValue;
  final Random _random = Random(42);

  EnhancedParticlePainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final paint = Paint()..style = PaintingStyle.fill;

    try {
      _drawParticleLayer(canvas, size, paint, 25, 0.08, 1.0, 0.5);
      _drawParticleLayer(canvas, size, paint, 15, 0.15, 1.5, 0.3);
      _drawParticleLayer(canvas, size, paint, 10, 0.25, 2.0, 0.2);
    } catch (e) {
      // Silently handle any painting errors
      print('Error painting particles: $e');
    }
  }

  void _drawParticleLayer(
    Canvas canvas,
    Size size,
    Paint paint,
    int count,
    double opacity,
    double maxRadius,
    double speed,
  ) {
    paint.color = Colors.white.withOpacity(opacity);

    for (int i = 0; i < count; i++) {
      try {
        final seed = i * 137.5;

        final baseX = (seed % size.width);
        final baseY = ((seed * 1.618) % size.height);

        final offsetY =
            (animationValue * speed * 150 + seed) % (size.height + 100);
        final offsetX = sin(animationValue * 2 + seed * 0.01) * 30;

        final radius = (sin(seed * 0.01) * 0.5 + 0.5) * maxRadius + 0.5;
        final pulse = sin(animationValue * 3 + seed * 0.02) * 0.4 + 0.8;
        final fadeOpacity = _calculateFadeOpacity(offsetY, size.height);

        paint.color = Colors.white.withOpacity(opacity * fadeOpacity);

        canvas.drawCircle(
          Offset((baseX + offsetX) % size.width, offsetY - 50),
          radius * pulse,
          paint,
        );
      } catch (e) {
        continue;
      }
    }
  }

  double _calculateFadeOpacity(double y, double screenHeight) {
    if (y < 0) return 0.0;
    if (y > screenHeight) return 0.0;
    if (y < 100) return y / 100;
    if (y > screenHeight - 100) return (screenHeight - y) / 100;
    return 1.0;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
