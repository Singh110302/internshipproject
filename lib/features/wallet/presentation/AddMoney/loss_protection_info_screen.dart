import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LossProtectionInfoScreen extends StatelessWidget {
  const LossProtectionInfoScreen({super.key});

  static const Color _primaryGreen = Color(0xFF1A5A0A);
  static const Color _borderYellow = Color(0xFFE3B931);
  static const Color _primaryBlue = Color(0xFF0056D2);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Center(
              child: Text(
                'What in NO MONEY LOSS',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ),
            Center(
              child: Text(
                'protection?',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(30, 30, 30, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _InfoCard(
              title: 'On PRONTOW your never lose your money.',
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      'EXAMPLE: If you add Rs. 100 you will get',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _ValueRow(
                    label: 'Shopping credits',
                    icon: 'assets/icons/prontow_coin.png',
                    value: '100',
                  ),
                  const SizedBox(height: 12),
                  _ValueRow(
                    label: 'Game tokens (Free)',
                    icon: 'assets/g_logo.png',
                    value: '100',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            _HighlightCard(
              color: const Color(0xFFFFE184),
              borderColor: _borderYellow,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'You can play games with game tokens only so losing or winnings a game never affects your shopping credits.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'So your shopping credits is always available for shopping.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _primaryGreen,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _HighlightCard(
              color: const Color(0xFFFFE184),
              borderColor: _borderYellow,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _BulletText(
                    'Play without worry or fear with your Game Tokens',
                    textColor: _primaryBlue,
                    bulletColor: _primaryBlue,
                    bold: true,
                  ),
                  SizedBox(height: 8),
                  _BulletText(
                    'That’s Great 👍',
                    textColor: _primaryBlue,
                    bulletColor: _primaryBlue,
                    bold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Center(
              child: Text(
                'Any Doubts',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
            Center(
              child: TextButton(
                onPressed: () {},
                child: Text(
                  'FAQs',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _primaryGreen,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final Widget body;

  const _InfoCard({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE8FFF0), // light green body background
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 🟩 Green Header
          Container(
            height: 80,
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF0F9D58), // solid green header
            ),
            child: Center(
              child: RichText(
                maxLines: 2,
                textAlign: TextAlign.center,
                text: TextSpan(
                  text: 'On ',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                  ),
                  children: [
                    TextSpan(
                      text: 'PRONTOW',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF20458F),
                      ),
                    ),
                    const TextSpan(
                      text: ' your never lose your money.',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 🧾 Body
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
            ).copyWith(top: 18, bottom: 20),
            child: body,
          ),
        ],
      ),
    );
  }
}

class _HighlightCard extends StatelessWidget {
  const _HighlightCard({
    required this.child,
    required this.color,
    required this.borderColor,
  });

  final Widget child;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,

        border: Border.all(color: borderColor, width: 2),
      ),
      child: Container(
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
        child: DefaultTextStyle(
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
            height: 1.45,
          ),
          child: child,
        ),
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.label,
    required this.icon,
    required this.value,
  });

  final String label;
  final String icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Image.asset(icon, width: 24, height: 24),
        const SizedBox(width: 8),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}

class _BulletText extends StatelessWidget {
  const _BulletText(
    this.text, {
    this.bold = false,
    this.textColor,
    this.bulletColor,
  });

  final String text;
  final bool bold;
  final Color? textColor;
  final Color? bulletColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '• ',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: bulletColor ?? Colors.black87,
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: textColor ?? Colors.black87,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
