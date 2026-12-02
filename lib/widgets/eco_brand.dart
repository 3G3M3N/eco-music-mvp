import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Qord Design System: Amplified Deep Royal Purple (Koyu Mor) Studio Identity
class EcoColors {
  static const Color bg = Color(0xFF07040F);
  static const Color bgDeepPurple = Color(0xFF1A0A38);
  static const Color surface = Color(0xFF100A1F);
  static const Color surfaceElevated = Color(0xFF18102E);
  static const Color surfaceHover = Color(0xFF231742);
  static const Color border = Color(0x24A855F7);
  static const Color borderStrong = Color(0x4D9333EA);

  // Koyu Mor (Deep Royal Purple) Brand Palette
  static const Color accentDeep = Color(0xFF4C1D95);
  static const Color accent = Color(0xFF7C3AED);
  static const Color accentBright = Color(0xFFA855F7);
  static const Color accentLavender = Color(0xFFD8B4FE);
  static const Color accentSecondary = Color(0xFF6D28D9);
  static const Color emerald = Color(0xFF10B981);
  static const Color rose = Color(0xFFF43F5E);
  static const Color amber = Color(0xFFF59E0B);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFFB3A6CE);
  static const Color textMuted = Color(0xFF786B96);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF9333EA), Color(0xFF5B21B6)],
  );

  static const LinearGradient cardSurfaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF140C28), Color(0xFF0C0718)],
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
        secondary: EcoColors.accentBright,
        surface: EcoColors.surface,
        error: EcoColors.rose,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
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

/// Lush Deep Royal Purple Studio Ambient Backdrop (Matches Login Screen Across Entire App)
class QordAmbientBackdrop extends StatelessWidget {
  final Widget child;
  const QordAmbientBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.85),
          radius: 1.35,
          colors: [
            EcoColors.accent.withValues(alpha: 0.24),
            EcoColors.accentDeep.withValues(alpha: 0.14),
            EcoColors.bg,
          ],
          stops: const [0.0, 0.42, 1.0],
        ),
      ),
      child: child,
    );
  }
}

/// Razor-Sharp Swiss Geometric "Qord" Brand Mark (Matches Play Store Icon 1:1)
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
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6D28D9), Color(0xFF240B4C)],
        ),
        borderRadius: BorderRadius.circular(size * 0.27),
        border: Border.all(
          color: EcoColors.accentLavender.withValues(alpha: 0.35),
          width: 1.0,
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: EcoColors.accent.withValues(alpha: 0.48),
                  blurRadius: size * 0.6,
                  spreadRadius: 0,
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: _QordSwissMarkPainter(),
      ),
    );
  }
}

class _QordSwissMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.475, size.height * 0.475);
    final radius = size.width * 0.265;
    final strokeW = radius * 0.34;

    // 100% symmetric open circular arc around 45 deg (80 deg -> +290 deg)
    final ringPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      80 * math.pi / 180,
      290 * math.pi / 180,
      false,
      ringPaint,
    );

    // Crisp lavender vinyl spindle center dot
    final dotPaint = Paint()
      ..color = EcoColors.accentLavender
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.20, dotPaint);

    // Precision 45-deg geometric diagonal chord slash
    final tailPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW * 0.94
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(center.dx + radius * 0.44, center.dy + radius * 0.44),
      Offset(center.dx + radius * 1.14, center.dy + radius * 1.14),
      tailPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Complete "Qord." Brand Lockup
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

/// Bespoke Minimal Vector Navigation Icons (Non-generic, Spotify/Linear stroke precision)
enum QordIconType { feed, upload, social, profile, collab }

class QordVectorIcon extends StatelessWidget {
  final QordIconType type;
  final double size;
  final Color color;
  final bool filled;

  const QordVectorIcon({
    super.key,
    required this.type,
    this.size = 22,
    required this.color,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _QordNavIconPainter(
          type: type,
          color: color,
          filled: filled,
        ),
      ),
    );
  }
}

class _QordNavIconPainter extends CustomPainter {
  final QordIconType type;
  final Color color;
  final bool filled;

  _QordNavIconPainter({
    required this.type,
    required this.color,
    required this.filled,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = filled ? w * 0.105 : w * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    switch (type) {
      case QordIconType.feed:
        // Precision 4-bar studio waveform icon
        final xs = [0.20, 0.40, 0.60, 0.80];
        final heights = filled
            ? [0.38, 0.78, 0.56, 0.44]
            : [0.34, 0.72, 0.50, 0.38];
        for (int i = 0; i < 4; i++) {
          final half = (heights[i] * h) / 2;
          canvas.drawLine(
            Offset(w * xs[i], h * 0.5 - half),
            Offset(w * xs[i], h * 0.5 + half),
            stroke,
          );
        }
        break;

      case QordIconType.upload:
        // Architectural rounded square with crisp studio plus
        final rrect = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.14, h * 0.14, w * 0.72, h * 0.72),
          Radius.circular(w * 0.22),
        );
        if (filled) {
          canvas.drawRRect(rrect, fill);
          final cutStroke = Paint()
            ..color = EcoColors.bg
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.10
            ..strokeCap = StrokeCap.round;
          canvas.drawLine(Offset(w * 0.5, h * 0.33), Offset(w * 0.5, h * 0.67), cutStroke);
          canvas.drawLine(Offset(w * 0.33, h * 0.5), Offset(w * 0.67, h * 0.5), cutStroke);
        } else {
          canvas.drawRRect(rrect, stroke);
          canvas.drawLine(Offset(w * 0.5, h * 0.34), Offset(w * 0.5, h * 0.66), stroke);
          canvas.drawLine(Offset(w * 0.34, h * 0.5), Offset(w * 0.66, h * 0.5), stroke);
        }
        break;

      case QordIconType.social:
        // Interlocking dual acoustic circles (community / collab / friends)
        final r = w * 0.26;
        final leftCenter = Offset(w * 0.37, h * 0.50);
        final rightCenter = Offset(w * 0.63, h * 0.50);
        if (filled) {
          canvas.drawCircle(leftCenter, r, stroke);
          canvas.drawCircle(rightCenter, r, fill..color = color.withValues(alpha: 0.25));
          canvas.drawCircle(rightCenter, r, stroke);
        } else {
          canvas.drawCircle(leftCenter, r, stroke);
          canvas.drawCircle(rightCenter, r, stroke);
        }
        break;

      case QordIconType.profile:
        // Minimal studio portrait silhouette
        if (filled) {
          canvas.drawCircle(Offset(w * 0.5, h * 0.32), w * 0.17, fill);
          final body = Path()
            ..moveTo(w * 0.18, h * 0.84)
            ..quadraticBezierTo(w * 0.18, h * 0.56, w * 0.50, h * 0.56)
            ..quadraticBezierTo(w * 0.82, h * 0.56, w * 0.82, h * 0.84)
            ..close();
          canvas.drawPath(body, fill);
        } else {
          canvas.drawCircle(Offset(w * 0.5, h * 0.32), w * 0.16, stroke);
          final body = Path()
            ..moveTo(w * 0.20, h * 0.84)
            ..quadraticBezierTo(w * 0.20, h * 0.58, w * 0.50, h * 0.58)
            ..quadraticBezierTo(w * 0.80, h * 0.58, w * 0.80, h * 0.84);
          canvas.drawPath(body, stroke);
        }
        break;

      case QordIconType.collab:
        // Sleek dual linked chord rings
        final r = w * 0.25;
        canvas.drawCircle(Offset(w * 0.36, h * 0.5), r, stroke);
        canvas.drawCircle(Offset(w * 0.64, h * 0.5), r, stroke);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _QordNavIconPainter oldDelegate) {
    return oldDelegate.type != type ||
        oldDelegate.color != color ||
        oldDelegate.filled != filled;
  }
}
