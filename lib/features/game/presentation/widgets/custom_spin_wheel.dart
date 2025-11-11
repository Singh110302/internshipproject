import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WheelSegment {
  final String label;
  final String subLabel;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;
  final String? assetIcon; // New property for asset path
  final double value;
  final String? gameTokenText; // Additional text for game tokens
  final String? gameTokenIcon; // Icon for game tokens

  WheelSegment({
    required this.label,
    this.subLabel = '',
    required this.backgroundColor,
    required this.textColor,
    this.icon,
    this.assetIcon, // Asset path for icon
    required this.value,
    this.gameTokenText, // Game token text like "+5% Game Token"
    this.gameTokenIcon, // Game token icon path
  });
}

class CustomSpinWheel extends StatefulWidget {
  final double size;
  final List<WheelSegment> segments;
  final Function(WheelSegment) onSpinComplete;
  final bool isSpinning;
  final double currentAngle;

  const CustomSpinWheel({
    Key? key,
    this.size = 300,
    required this.segments,
    required this.onSpinComplete,
    this.isSpinning = false,
    this.currentAngle = 0,
  }) : super(key: key);

  @override
  State<CustomSpinWheel> createState() => _CustomSpinWheelState();
}

class _CustomSpinWheelState extends State<CustomSpinWheel> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 330,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Main wheel
          Transform.rotate(
            angle: widget.currentAngle,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Wheel background and text
                CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: WheelPainter(segments: widget.segments),
                ),
                // Asset icons overlay
                ...widget.segments.asMap().entries.expand((entry) {
                  int index = entry.key;
                  WheelSegment segment = entry.value;
                  List<Widget> icons = [];
                  
                  final segmentAngle = (2 * pi) / widget.segments.length;
                  final angle = (index * segmentAngle) - pi / 2 + (segmentAngle / 2);
                  
                  // Main cash winnings icon (money)
                  if (segment.assetIcon != null) {
                    final radius = widget.size * 0.28; // Position for money icons
                    final x = cos(angle) * radius;
                    final y = sin(angle) * radius;
                    
                    icons.add(Positioned(
                      left: (widget.size / 2) + x - 12,
                      top: (widget.size / 2) + y - 14,
                      child: Image.asset(
                        segment.assetIcon!,
                        width: 20,
                        height: 20,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.monetization_on,
                            color: segment.textColor,
                            size: 24,
                          );
                        },
                      ),
                    ));
                  }
                  
                  // Game token icon (g_logo2.png) - positioned lower
                  if (segment.gameTokenIcon != null) {
                    final gameTokenRadius = widget.size * 0.08; // Closer to center
                    final gameTokenX = cos(angle) * gameTokenRadius;
                    final gameTokenY = sin(angle) * gameTokenRadius;
                    
                    icons.add(Positioned(
                      left: (widget.size / 2) + gameTokenX - 14,
                      top: (widget.size / 2) + gameTokenY - 14,
                      child: Image.asset(
                        segment.gameTokenIcon!,
                        width: 24,
                        height: 24,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.star,
                            color: segment.textColor,
                            size: 22,
                          );
                        },
                      ),
                    ));
                  }
                  
                  return icons;
                }).toList(),
              ],
            ),
          ),
          
          // Center hub
          Container(
            width: 30,
            height: 30,
            child: Icon(
              Icons.water_drop,
              color: Colors.amber,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}

class WheelPainter extends CustomPainter {
  final List<WheelSegment> segments;

  WheelPainter({required this.segments});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    final segmentAngle = 2 * pi / segments.length;

    // Draw outer golden border
    final outerBorderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..shader = LinearGradient(
        colors: [Color(0xFFFFD700), Color(0xFFFF8C00), Color(0xFFFFD700)],
      ).createShader(Rect.fromCircle(center: center, radius: radius + 4));

    canvas.drawCircle(center, radius, outerBorderPaint);

    // Draw segments
    for (int i = 0; i < segments.length; i++) {
      final startAngle = i * segmentAngle - pi / 2;
      
      // Segment background
      final segmentPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = segments[i].backgroundColor;

      final path = Path();
      path.moveTo(center.dx, center.dy);
      path.arcTo(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        segmentAngle,
        false,
      );
      path.close();

      canvas.drawPath(path, segmentPaint);

      // Segment border with gradient
      final borderPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..shader = LinearGradient(
          colors: [
            Colors.grey, // Gold
            Colors.grey, // Light Gold
            Colors.grey, // Gold
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));

      canvas.drawPath(path, borderPaint);

      // Draw text and icons
      _drawSegmentContent(canvas, center, radius, startAngle, segmentAngle, segments[i]);
    }

    // Draw inner border with gradient
    final innerBorderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..shader = LinearGradient(
        colors: [
          Color(0xFFFFD700), // Gold
          Color(0xFFFFE55C), // Light Gold
          Color(0xFFFF8C00), // Orange
          Color(0xFFFFD700), // Gold
        ],
        stops: [0.0, 0.3, 0.7, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, innerBorderPaint);
  }

  void _drawSegmentContent(Canvas canvas, Offset center, double radius, 
      double startAngle, double segmentAngle, WheelSegment segment) {
    final middleAngle = startAngle + segmentAngle / 2;
    
    canvas.save();
    
    // Draw curved text following the wheel segments like in the image
    _drawCurvedText(canvas, center, radius, startAngle, segmentAngle, segment);
    
    canvas.restore();
  }

  void _drawCurvedText(Canvas canvas, Offset center, double radius, 
      double startAngle, double segmentAngle, WheelSegment segment) {
    
    // Position for percentage at outer arc
    final percentRadius = radius * 0.80;
    final percentAngle = startAngle + segmentAngle * 0.5; // Center of segment
    
    _drawTextAtAngle(canvas, center, percentRadius, percentAngle, 
        segment.label, 20, FontWeight.w500, segment.textColor);
    
    // Position for "Cash Winnings" on same line - inner arc
    final subLabelRadius = radius * 0.7;
    final subLabelAngle = startAngle + segmentAngle * 0.5; // Center of segment
    
    _drawTextAtAngle(canvas, center, subLabelRadius, subLabelAngle, 
        segment.subLabel, 9, FontWeight.w600, segment.textColor);
    
    // Draw game token text if available (like "+5% Game Tokens")
    if (segment.gameTokenText != null) {
      // Split the game token text ("+5%\nGame Tokens" -> ["+5%", "Game Tokens"])
      final lines = segment.gameTokenText!.split('\n');
      if (lines.length >= 2) {
        final percentage = lines[0]; // "+5%"
        final gameTokenLabel = lines[1]; // "Game Tokens"
        
        // Draw larger percentage text ("+5%") - more prominent
        final percentageRadius = radius * 0.45;
        final percentageAngle = startAngle + segmentAngle * 0.5;
        
        _drawTextAtAngle(canvas, center, percentageRadius, percentageAngle, 
            percentage, 10, FontWeight.w700, segment.textColor);
        
        // Draw smaller "Game Tokens" text below
        final tokenLabelRadius = radius * 0.38;
        final tokenLabelAngle = startAngle + segmentAngle * 0.5;
        
        _drawTextAtAngle(canvas, center, tokenLabelRadius, tokenLabelAngle, 
            gameTokenLabel, 7, FontWeight.w500, segment.textColor);
      } else {
        // Fallback for single line text
        final gameTokenRadius = radius * 0.46;
        final gameTokenAngle = startAngle + segmentAngle * 0.5;
        
        _drawTextAtAngle(canvas, center, gameTokenRadius, gameTokenAngle, 
            segment.gameTokenText!, 8, FontWeight.w500, segment.textColor);
      }
    }
    
    // Icons are now handled as asset overlays in the widget, not in the painter
  }

  void _drawTextAtAngle(Canvas canvas, Offset center, double radius, double angle, 
      String text, double fontSize, FontWeight fontWeight, Color color) {
    
    final textX = center.dx + cos(angle) * radius;
    final textY = center.dy + sin(angle) * radius;
    
    canvas.save();
    canvas.translate(textX, textY);
    
    // Make ALL text segments match the 85% segment orientation
    double textRotation = angle + pi / 2; // Base rotation perpendicular to radius
    
    // Apply the SAME rotation logic for ALL segments (like 85% segment)
    // No conditional flipping - all segments use identical orientation
    canvas.rotate(textRotation);
    
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: GoogleFonts.poppins(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(-textPainter.width / 2, -textPainter.height / 2));
    
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class SpinWheelPointer extends StatelessWidget {
  const SpinWheelPointer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 0,
      height: 0,
      child: CustomPaint(
        painter: PointerPainter(),
      ),
    );
  }
}

class PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Color(0xFFFFD700)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path();
    path.moveTo(0, -20); // Top point
    path.lineTo(-15, -10); // Left base
    path.lineTo(15, -10); // Right base
    path.close();

    // Draw shadow
    canvas.save();
    canvas.translate(2, 2);
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, shadowPaint);
    canvas.restore();

    // Draw main pointer
    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class WinningPointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Main pointer body
    final pointerPaint = Paint()
      ..color = Colors.yellow.shade900
      ..style = PaintingStyle.fill;

    // White border for visibility
    final borderPaint = Paint()
      ..color = Colors.transparent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16;

    // Shadow paint
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.4)
      ..style = PaintingStyle.fill;


    final path = Path();
    path.moveTo(0, 20);
    path.lineTo(-12, -10); // Left top
    path.lineTo(12, -10); // Right top
    path.close();


    canvas.save();
    canvas.translate(2, 2);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();

    canvas.drawPath(path, borderPaint);

    canvas.drawPath(path, pointerPaint);

    final circlePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(0, -10), 4, circlePaint);

    final circleOutlinePaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(Offset(0, -10), 4, circleOutlinePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}