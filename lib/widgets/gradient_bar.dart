import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

// Emerald background: lighter in the middle, darker towards both sides.
// Used behind the student AppBars, the "Back to main page" bar and the SDG 4 card.
class GradientBar extends StatelessWidget {
  // How far the glow reaches, compared with the shorter side of the box.
  // A wide, short bar needs a bigger number than a card.
  final double radius;
  final BoxBorder? border;
  final BorderRadius? borderRadius;
  final Widget? child;

  const GradientBar({
    super.key,
    this.radius = 2.5,
    this.border,
    this.borderRadius,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: radius,
          colors: [
            AppColors.of(context).gradientCentre,
            AppColors.of(context).gradientEdge,
          ],
        ),
        border: border,
        borderRadius: borderRadius,
      ),
      // Without a child (behind an AppBar) it fills all the space it gets
      child: child ?? const SizedBox.expand(),
    );
  }
}
