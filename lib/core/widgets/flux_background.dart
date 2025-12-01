import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:health_coach/core/theme/app_colors.dart';

class FluxBackground extends StatefulWidget {
  final Widget child;

  const FluxBackground({Key? key, required this.child}) : super(key: key);

  @override
  State<FluxBackground> createState() => _FluxBackgroundState();
}

class _FluxBackgroundState extends State<FluxBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.voidBackground,
      body: Stack(
        children: [
          // Deep Sea Base
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(gradient: AppColors.voidGradient),
            ),
          ),

          // Moving Aurora 1 (Purple)
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Positioned(
                top: -100 + (sin(_controller.value * 2 * pi) * 50),
                left: -100 + (cos(_controller.value * 2 * pi) * 30),
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.neonPurple.withOpacity(0.3),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          // Moving Aurora 2 (Cyan)
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Positioned(
                bottom: -100 - (cos(_controller.value * 2 * pi) * 50),
                right: -100 - (sin(_controller.value * 2 * pi) * 30),
                child: Container(
                  width: 350,
                  height: 350,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.cyanLuminescence.withOpacity(0.2),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          // Moving Aurora 3 (Lime)
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Positioned(
                top: MediaQuery.of(context).size.height / 2,
                left: -150 + (sin(_controller.value * pi) * 100),
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.electricLime.withOpacity(0.15),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          // Blur Mesh
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
              // For performance, we just rely on the gradient transparency.
              // But to make it "Mesh" like, we can add a subtle overlay.
              child: Container(color: Colors.transparent),
            ),
          ),

          // Content
          SafeArea(child: widget.child),
        ],
      ),
    );
  }
}
