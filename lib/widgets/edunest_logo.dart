import 'package:flutter/material.dart';

// EduNest logo: a graduation cap resting in a nest.
class EduNestLogo extends StatelessWidget {
  final double size;

  const EduNestLogo({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFF222222), width: size * 0.04),
        borderRadius: BorderRadius.circular(size * 0.18),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The nest: a bowl shape, flat on top and round underneath
          Positioned(
            bottom: size * 0.12,
            child: Container(
              width: size * 0.66,
              height: size * 0.28,
              decoration: BoxDecoration(
                color: const Color(0xFF2C4A6E),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(size * 0.28),
                ),
              ),
            ),
          ),
          // The graduation cap
          Positioned(
            top: size * 0.04,
            child: Icon(
              Icons.school,
              size: size * 0.66,
              color: const Color(0xFF18725F),
            ),
          ),
        ],
      ),
    );
  }
}
