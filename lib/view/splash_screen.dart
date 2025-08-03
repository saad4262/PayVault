import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:payvault/controller/splash_controller.dart';

class PaymentSplashScreen extends StatelessWidget {
  const PaymentSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.delete<SplashController>();
    final controller = Get.put(SplashController());

    return Scaffold(
      backgroundColor: const Color(0xff0a0a0a),
      body: Obx(() {
        // Only build UI when controller is properly initialized
        if (!controller.isInitialized.value) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white54),
          );
        }

        return Stack(
          children: [
            _buildAnimatedBackground(controller),
            _buildFloatingParticles(controller),
            _buildAnimatedCard(controller),
            SizedBox(height: 100),
            _buildPaymentText(controller),
            _buildLoadingIndicator(),
            // if (Get.currentRoute == '/splash') 
            // _buildDebugButton(controller),
          ],
        );
      }),
    );
  }

  Widget _buildAnimatedBackground(SplashController controller) {
    return Obx(
      () => AnimatedContainer(
        duration: const Duration(milliseconds: 2000),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(
                0xff0a0a0a,
              ).withOpacity(controller.backgroundOpacity.value),
              const Color(
                0xff1a1a2e,
              ).withOpacity(controller.backgroundOpacity.value),
              const Color(
                0xff16213e,
              ).withOpacity(controller.backgroundOpacity.value),
              const Color(
                0xff0f3460,
              ).withOpacity(controller.backgroundOpacity.value),
            ],
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.5,
              colors: [Colors.white.withOpacity(0.05), Colors.transparent],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingParticles(SplashController controller) {
    return AnimatedBuilder(
      animation: controller.particleAnimation,
      builder: (context, child) {
        return CustomPaint(
          painter: EnhancedParticlePainter(controller.particleAnimation.value),
          size: Size.infinite,
        );
      },
    );
  }

  Widget _buildAnimatedCard(SplashController controller) {
    return Center(
      child: Obx(
        () => Visibility(
          visible: controller.showCard.value,
          child: AnimatedBuilder(
            animation: controller.animationController,
            builder: (context, child) {
              final screenHeight = MediaQuery.of(context).size.height;

              final slideOffset =
                  controller.cardSlideAnimation.value * screenHeight;

              final bounceOffset =
                  controller.cardBounceAnimation.value > 0
                      ? sin(controller.cardBounceAnimation.value * pi) * 10
                      : 0.0;

              return Transform.translate(
                offset: Offset(0, slideOffset + bounceOffset),
                child: Transform.rotate(
                  angle: controller.cardRotateAnimation.value,
                  child: Transform.scale(
                    scale: controller.cardScaleAnimation.value,
                    child: _buildCreditCard(),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCreditCard() {
    return Container(
      height: 200,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xff667eea), Color(0xff764ba2), Color(0xfff093fb)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 30,
            offset: const Offset(0, 20),
            spreadRadius: 5,
          ),
          BoxShadow(
            color: const Color(0xff667eea).withOpacity(0.5),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Shine effect
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.3),
                  Colors.transparent,
                  Colors.white.withOpacity(0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Card content
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 50,
                      height: 35,
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.amber.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: SvgPicture.asset(
                        'assets/images/sim.svg',
                        // color: Colors.white,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const Text(
                      'VISA',
                      style: TextStyle(
                        fontFamily: 'Poppins',

                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        shadows: [
                          Shadow(
                            color: Colors.black26,
                            offset: Offset(0, 2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                // Card number
                const Text(
                  'XXXX XXX XXXX 4242',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 3,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        offset: Offset(0, 1),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Bottom row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CARDHOLDER',
                          style: TextStyle(
                            fontFamily: 'Poppins',

                            color: Colors.white.withOpacity(0.8),
                            fontSize: 10,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'SAAD',
                          style: TextStyle(
                            fontFamily: 'Poppins',

                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'EXPIRES',
                          style: TextStyle(
                            fontFamily: 'Poppins',

                            color: Colors.white.withOpacity(0.8),
                            fontSize: 10,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          '12/25',
                          style: TextStyle(
                            fontFamily: 'Poppins',

                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentText(SplashController controller) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 400),
        child: Obx(
          () => AnimatedOpacity(
            opacity: controller.showPaymentText.value ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 1000),
            child: AnimatedBuilder(
              animation: controller.textFadeAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: 0.7 + (controller.textFadeAnimation.value * 0.3),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ShaderMask(
                        shaderCallback:
                            (bounds) => const LinearGradient(
                              colors: [
                                Color(0xff667eea),
                                Color(0xfff093fb),
                                Color(0xff667eea),
                              ],
                            ).createShader(bounds),
                        child: const Text(
                          'PayVault',
                          style: TextStyle(
                            fontFamily: 'Poppins',

                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Secure & Fast Transactions',
                        style: TextStyle(
                          fontFamily: 'Poppins',

                          color: Colors.white.withOpacity(0.9),
                          fontSize: 10,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Positioned(
      bottom: 50,
      left: 0,
      right: 0,
      child: Center(
        child: SizedBox(
          width: 100,
          height: 100,
          child: Lottie.asset('assets/images/loading.json', repeat: true),
        ),
      ),
    );
  }

  Widget _buildDebugButton(SplashController controller) {
    return Positioned(
      top: 50,
      right: 20,
      child: FloatingActionButton.small(
        onPressed: () => controller.restartAnimation(),
        backgroundColor: Colors.white24,
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }
}

