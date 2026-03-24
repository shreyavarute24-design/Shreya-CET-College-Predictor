import 'package:flutter/material.dart';

/// Drop-in replacement for the login page icon.
/// Usage:
///   const AppLogo()           — default size (80)
///   AppLogo(size: 96)         — custom size
///   AppLogo(showGlow: false)  — no glow effect
class AppLogo extends StatelessWidget {
  final double size;
  final bool   showGlow;

  const AppLogo({
    super.key,
    this.size     = 80,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width:  size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.25),
        gradient: const LinearGradient(
          colors: [Color(0xFF1E2D6B), Color(0xFF2D1F5E)],
          begin: Alignment.topLeft,
          end:   Alignment.bottomRight,
        ),
        border: Border.all(
          color: const Color(0xFF4F7EFF).withOpacity(0.5),
          width: 1.5,
        ),
        boxShadow: showGlow
            ? [
          BoxShadow(
            color:      const Color(0xFF4F7EFF).withOpacity(0.35),
            blurRadius: size * 0.5,
            spreadRadius: 2,
          ),
          BoxShadow(
            color:      const Color(0xFF7C3AED).withOpacity(0.2),
            blurRadius: size * 0.8,
            spreadRadius: 4,
          ),
        ]
            : [],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Subtle inner shine
          Positioned(
            top: size * 0.08,
            left: size * 0.12,
            right: size * 0.12,
            child: Container(
              height: size * 0.25,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.2),
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.12),
                    Colors.transparent,
                  ],
                  begin: Alignment.topCenter,
                  end:   Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // CET text logo (no image dependency)
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Graduation cap icon
              Icon(
                Icons.school_rounded,
                color: Colors.white,
                size:  size * 0.42,
              ),
              SizedBox(height: size * 0.04),
              // "CET" text
              Text(
                'CET',
                style: TextStyle(
                  color:      Colors.white,
                  fontSize:   size * 0.2,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  height: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}