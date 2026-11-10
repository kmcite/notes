import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:notes/theme/liquid/liquid_palette.dart';

class LiquidScaffold extends StatelessWidget {
  const LiquidScaffold({
    super.key,
    required this.palette,
    required this.body,
    this.top,
    this.floatingActionButton,
    this.resizeToAvoidBottomInset = true,
  });

  final LiquidPalette palette;
  final Widget body;
  final Widget? top;
  final Widget? floatingActionButton;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: palette.systemOverlay,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        floatingActionButton: floatingActionButton,
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              ?top,
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}
