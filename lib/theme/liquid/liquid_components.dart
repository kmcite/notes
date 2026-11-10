import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:notes/theme/liquid/liquid_palette.dart';
import 'package:notes/theme/liquid/liquid_surface.dart';

class LiquidCanvas extends StatelessWidget {
  const LiquidCanvas({super.key, required this.palette, required this.child});

  final LiquidPalette palette;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.canvasTop, palette.canvasBottom],
        ),
      ),
      child: child,
    );
  }
}

class LiquidIconButton extends StatelessWidget {
  const LiquidIconButton({
    super.key,
    required this.palette,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.destructive = false,
  });

  final LiquidPalette palette;
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive
        ? palette.destructive
        : onPressed == null
        ? palette.tertiary
        : palette.label;

    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed == null
          ? null
          : () {
              HapticFeedback.lightImpact();
              onPressed!();
            },
      icon: Icon(icon, color: color, size: 22),
      style: IconButton.styleFrom(
        minimumSize: const Size(40, 40),
        backgroundColor: palette.glassFill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: palette.glassStroke),
        ),
      ),
    );
  }
}

class LiquidPrimaryButton extends StatelessWidget {
  const LiquidPrimaryButton({
    super.key,
    required this.palette,
    required this.label,
    required this.onPressed,
    this.destructive = false,
    this.filled = true,
  });

  final LiquidPalette palette;
  final String label;
  final VoidCallback onPressed;
  final bool destructive;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    if (!filled) {
      return OutlinedButton(
        onPressed: onPressed,
        child: Text(label),
      );
    }
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: destructive ? palette.destructive : palette.accent,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: () {
        HapticFeedback.mediumImpact();
        onPressed();
      },
      child: Text(label),
    );
  }
}

class LiquidTextField extends StatelessWidget {
  const LiquidTextField({
    super.key,
    required this.palette,
    required this.label,
    required this.initialValue,
    required this.onChanged,
    this.minLines = 1,
    this.maxLines = 1,
  });

  final LiquidPalette palette;
  final String label;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final int minLines;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: palette.caption),
        const SizedBox(height: 6),
        TextFormField(
          initialValue: initialValue,
          minLines: minLines,
          maxLines: maxLines,
          style: palette.body,
          cursorColor: palette.accent,
          decoration: InputDecoration(
            filled: true,
            fillColor: palette.fieldFill,
            hintStyle: palette.hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: palette.separator),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: palette.separator),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: palette.accent, width: 1.5),
            ),
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class LiquidNoteCard extends StatelessWidget {
  const LiquidNoteCard({
    super.key,
    required this.palette,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final LiquidPalette palette;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: palette.fieldFill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: palette.separator),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.isEmpty ? 'Untitled' : title,
                      style: palette.title.copyWith(fontSize: 17),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: palette.bodySecondary.copyWith(fontSize: 14),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

class LiquidTopBar extends StatelessWidget {
  const LiquidTopBar({
    super.key,
    required this.palette,
    required this.title,
    required this.actions,
    this.subtitle,
  });

  final LiquidPalette palette;
  final String title;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: LiquidSurface(
          palette: palette,
          blur: true,
          borderRadius: 20,
          elevation: LiquidElevation.high,
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: palette.largeTitle.copyWith(fontSize: 24)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: palette.bodySecondary),
                    ],
                  ],
                ),
              ),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}

class LiquidEmptyState extends StatelessWidget {
  const LiquidEmptyState({
    super.key,
    required this.palette,
    required this.icon,
    required this.message,
  });

  final LiquidPalette palette;
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: LiquidSurface(
        palette: palette,
        blur: true,
        borderRadius: 20,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: palette.accent),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center, style: palette.bodySecondary),
          ],
        ),
      ),
    );
  }
}
