import 'dart:math';
import 'package:flutter/material.dart';
import 'package:health_coach/core/theme/app_colors.dart';

class OrbitNavigation extends StatefulWidget {
  final Function(int) onItemSelected;
  final int currentIndex;

  const OrbitNavigation({
    Key? key,
    required this.onItemSelected,
    required this.currentIndex,
  }) : super(key: key);

  @override
  State<OrbitNavigation> createState() => _OrbitNavigationState();
}

class _OrbitNavigationState extends State<OrbitNavigation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _expandAnimation;
  late Animation<double> _rotateAnimation;
  bool _isOpen = false;

  final List<IconData> _icons = [
    Icons.grid_view_rounded, // Home
    Icons.directions_run_rounded, // Run
    Icons.auto_awesome_rounded, // AI
    Icons.history_rounded, // History
  ];

  final List<String> _labels = ['Home', 'Run', 'AI', 'History'];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );
    _rotateAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    setState(() {
      _isOpen = !_isOpen;
      if (_isOpen) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      height: 250,
      child: Stack(
        alignment: Alignment.bottomRight,
        clipBehavior: Clip.none,
        children: [
          // Orbit Items
          ...List.generate(_icons.length, (index) {
            final angle = pi + (index * (pi / 2) / (_icons.length - 1));
            final radius = 100.0;
            return AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final x = radius * cos(angle) * _expandAnimation.value;
                final y = radius * sin(angle) * _expandAnimation.value;
                return Positioned(
                  right: 20 - x, // Adjust for bottom right alignment
                  bottom: 20 - y,
                  child: Transform.scale(
                    scale: _expandAnimation.value,
                    child: GestureDetector(
                      onTap: () {
                        widget.onItemSelected(index);
                        _toggleMenu();
                      },
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: widget.currentIndex == index
                              ? AppColors.electricLime
                              : AppColors.deepSea,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: widget.currentIndex == index
                                ? Colors.transparent
                                : AppColors.glassBorder,
                            width: 1,
                          ),
                          boxShadow: widget.currentIndex == index
                              ? AppColors.glow(AppColors.electricLime)
                              : [],
                        ),
                        child: Icon(
                          _icons[index],
                          color: widget.currentIndex == index
                              ? Colors.black
                              : AppColors.textSecondary,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          }),

          // Main Trigger Button
          Positioned(
            right: 20,
            bottom: 20,
            child: GestureDetector(
              onTap: _toggleMenu,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _rotateAnimation.value * pi / 4,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: _isOpen
                            ? AppColors.errorGradient
                            : AppColors.fluxGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color:
                                (_isOpen
                                        ? AppColors.error
                                        : AppColors.neonPurple)
                                    .withOpacity(0.5),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
