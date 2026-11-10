import 'package:flutter/material.dart';
import 'package:notes/theme/liquid/liquid_palette.dart';
import 'package:notes/theme/liquid/liquid_scaffold.dart';
import 'package:notes/theme/liquid/liquid_surface.dart';

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key, required this.palette});

  final LiquidPalette palette;

  @override
  Widget build(BuildContext context) {
    return LiquidScaffold(
      palette: palette,
      body: Center(
        child: LiquidSurface(
          palette: palette,
          blur: true,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: palette.accent),
              ),
              const SizedBox(height: 14),
              Text('Loading notes…', style: palette.bodySecondary),
            ],
          ),
        ),
      ),
    );
  }
}
