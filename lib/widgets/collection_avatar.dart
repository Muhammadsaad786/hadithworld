import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Rounded square badge displaying a collection's two-letter short code,
/// with a color seeded from the slug so each collection has a stable hue.
class CollectionAvatar extends StatelessWidget {
  final String shortCode;
  final String seed;
  final double size;

  const CollectionAvatar({
    super.key,
    required this.shortCode,
    required this.seed,
    this.size = 52,
  });

  Color _colorFor(String s) {
    final hues = <Color>[
      AppColors.primary,
      AppColors.primaryLight,
      const Color(0xFF2E5E47),
      const Color(0xFF3A6B4E),
      const Color(0xFF154734),
      const Color(0xFF1F5E46),
      const Color(0xFF266A4C),
    ];
    var h = 0;
    for (final cu in s.codeUnits) {
      h = (h * 31 + cu) & 0x7fffffff;
    }
    return hues[h % hues.length];
  }

  @override
  Widget build(BuildContext context) {
    final bg = _colorFor(seed);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [bg, Color.lerp(bg, Colors.black, 0.25)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: AppColors.accent.withOpacity(0.6), width: 1.2),
      ),
      alignment: Alignment.center,
      child: Text(
        shortCode,
        style: TextStyle(
          color: AppColors.accentSoft,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
