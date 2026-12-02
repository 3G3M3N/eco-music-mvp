import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// eco. Design System: Colors, Surface Tokens & Typography
class EcoColors {
  static const Color bg = Color(0xFF050507);
  static const Color surface = Color(0xFF0B0C11);
  static const Color surfaceElevated = Color(0xFF12141C);
  static const Color surfaceHover = Color(0xFF181B26);
  static const Color border = Color(0x14FFFFFF);
  static const Color borderStrong = Color(0x26FFFFFF);

  static const Color accent = Color(0xFF8B5CF6);
  static const Color accentBright = Color(0xFFA855F7);
  static const Color accentSecondary = Color(0xFF6366F1);
  static const Color emerald = Color(0xFF10B981);
  static const Color rose = Color(0xFFF43F5E);
  static const Color amber = Color(0xFFF59E0B);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentBright, accentSecondary],
  );
}

class EcoTheme {
  static ThemeData buildDarkTheme() {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
      bodyColor: EcoColors.textPrimary,
      displayColor: EcoColors.textPrimary,
    );

    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: EcoColors.bg,
      textTheme: textTheme,
      colorScheme: const ColorScheme.dark(
        primary: EcoColors.accent,
        secondary: EcoColors.emerald,
        surface: EcoColors.surface,
        error: EcoColors.rose,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: EcoColors.bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          color: EcoColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: EcoColors.surfaceElevated,
        contentTextStyle: GoogleFonts.plusJakartaSans(
          color: EcoColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: EcoColors.borderStrong),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: const DividerThemeData(
        color: EcoColors.border,
        thickness: 1,
      ),
    );
  }
}

/// Custom Vector "eco." Brand Mark (Acoustic Echo Rings)
class EcoLogoMark extends StatelessWidget {
  final double size;
  final bool showGlow;

  const EcoLogoMark({
    super.key,
    this.size = 32,
    this.showGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF0E1018),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: EcoColors.accentBright.withValues(alpha: 0.45),
          width: 1.1,
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: EcoColors.accent.withValues(alpha: 0.35),
                  blurRadius: size * 0.65,
                  spreadRadius: 0,
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: _EcoMarkPainter(),
      ),
    );
  }
}

class _EcoMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width * 0.34;
    final innerR = size.width * 0.20;
    final dotR = size.width * 0.085;

    final grad = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFC084FC), Color(0xFF6366F1)],
    ).createShader(Rect.fromCircle(center: center, radius: outerR));

    // Outer acoustic echo arc
    final outerPaint = Paint()
      ..shader = grad
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.075
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerR),
      -math.pi * 0.72,
      math.pi * 1.48,
      false,
      outerPaint,
    );

    // Inner bright echo arc
    final innerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.08
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: innerR),
      -math.pi * 0.55,
      math.pi * 1.15,
      false,
      innerPaint,
    );

    // Core pulse dot
    final dotPaint = Paint()
      ..shader = grad
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, dotR, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Complete "eco." Brand Lockup (Custom Vector Mark + Space Grotesk Wordmark)
class EcoBrandLockup extends StatelessWidget {
  final double markSize;
  final double fontSize;
  final bool showGlow;

  const EcoBrandLockup({
    super.key,
    this.markSize = 28,
    this.fontSize = 21,
    this.showGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        EcoLogoMark(size: markSize, showGlow: showGlow),
        SizedBox(width: markSize * 0.32),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'eco',
                style: GoogleFonts.spaceGrotesk(
                  color: Colors.white,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.9,
                  height: 1.0,
                ),
              ),
              TextSpan(
                text: '.',
                style: GoogleFonts.spaceGrotesk(
                  color: EcoColors.accentBright,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
