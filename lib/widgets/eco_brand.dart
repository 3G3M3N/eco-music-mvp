import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Qord Design System: Deep Purple (Koyu Mor) Identity, Surface Tokens & Typography
class EcoColors {
  static const Color bg = Color(0xFF06040A);
  static const Color surface = Color(0xFF0D0A14);
  static const Color surfaceElevated = Color(0xFF151122);
  static const Color surfaceHover = Color(0xFF1D1730);
  static const Color border = Color(0x18C4B5FD);
  static const Color borderStrong = Color(0x33A855F7);

  // Koyu Mor (Deep Royal Purple) Brand Palette
  static const Color accentDeep = Color(0xFF5B21B6);
  static const Color accent = Color(0xFF7C3AED);
  static const Color accentBright = Color(0xFFA855F7);
  static const Color accentSecondary = Color(0xFF6D28D9);
  static const Color emerald = Color(0xFF10B981);
  static const Color rose = Color(0xFFF43F5E);
  static const Color amber = Color(0xFFF59E0B);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFFA59EB8);
  static const Color textMuted = Color(0xFF6F6885);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentBright, accentDeep],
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

/// Custom Vector "Qord" Brand Mark (Deep Purple Concentric Acoustic Q Monogram)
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
        gradient: const RadialGradient(
          colors: [Color(0xFF26124A), Color(0xFF0A0614)],
          radius: 0.9,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: EcoColors.accentBright.withValues(alpha: 0.55),
          width: 1.1,
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: EcoColors.accent.withValues(alpha: 0.45),
                  blurRadius: size * 0.7,
                  spreadRadius: 0,
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: _QordMarkPainter(),
      ),
    );
  }
}

class _QordMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.48, size.height * 0.48);
    final outerR = size.width * 0.31;
    final innerR = size.width * 0.18;

    final grad = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFC084FC), Color(0xFF6D28D9)],
    ).createShader(Rect.fromCircle(center: center, radius: outerR));

    // Outer acoustic vinyl Q ring
    final outerPaint = Paint()
      ..shader = grad
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.085
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerR),
      math.pi * 0.36,
      math.pi * 1.72,
      false,
      outerPaint,
    );

    // Crisp white inner harmonic arc
    final innerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.07
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: innerR),
      -math.pi * 0.65,
      math.pi * 1.15,
      false,
      innerPaint,
    );

    // Signature Q diagonal chord tail
    final tailPaint = Paint()
      ..shader = grad
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.095
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.55, size.height * 0.56),
      Offset(size.width * 0.80, size.height * 0.81),
      tailPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Complete "Qord." Brand Lockup (Custom Vector Q Mark + Space Grotesk Wordmark)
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
        SizedBox(width: markSize * 0.30),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Qord',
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
