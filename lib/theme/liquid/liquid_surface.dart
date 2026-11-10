import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:notes/theme/liquid/liquid_palette.dart';

enum LiquidElevation { low, medium, high }

/// Frosted panel. [blur] is for chrome (bars, sheets)—not list tiles.
class LiquidSurface extends StatelessWidget {
  const LiquidSurface({
    super.key,
    required this.palette,
    required this.child,
    this.borderRadius = 20,
    this.padding,
    this.elevation = LiquidElevation.medium,
    this.blur = false,
    this.blurSigma = 16,
  });

  final LiquidPalette palette;
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final LiquidElevation elevation;
  final bool blur;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final shadowOpacity = switch (elevation) {
      LiquidElevation.low => 0.07,
      LiquidElevation.medium => 0.12,
      LiquidElevation.high => 0.18,
    };

    final panel = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        color: palette.glassFill,
        border: Border.all(color: palette.glassStroke),
        boxShadow: [
          BoxShadow(
            color: palette.shadow.withValues(alpha: shadowOpacity),
            blurRadius: switch (elevation) {
              LiquidElevation.low => 10,
              LiquidElevation.medium => 18,
              LiquidElevation.high => 26,
            },
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned(
              top: 0,
              left: 16,
              right: 16,
              child: Container(
                height: 1,
                color: palette.isDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : Colors.white.withValues(alpha: 0.65),
              ),
            ),
            Padding(padding: padding ?? EdgeInsets.zero, child: child),
          ],
        ),
      ),
    );

    if (!blur) return panel;

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: panel,
        ),
      ),
    );
  }
}
