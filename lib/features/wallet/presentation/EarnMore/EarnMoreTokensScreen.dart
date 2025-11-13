import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prontow_flutter_app/features/game/presentation/gamezone/game_dashboard_screen.dart';

import '../../../game/presentation/gamezone/game_zone_screen.dart';
import '../../../game/presentation/gamezone/spin_wheel.dart';

const Color _primaryGreen = Color(0xFF4CAF50);
const Color _lightGreenBackground = Color(0xFFE8F5E9);
const Color _darkGreenText = Color(0xFF1A5A0A);
const Color _greyButtonColor = Color(0xFFE0E0E0);
const Color _darkerGreyText = Color(0xFF424242);
const Color _arrowColor = Color(0xFF757575);

class EarnMoreTokensScreen extends StatelessWidget {
  const EarnMoreTokensScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Ensure scaffold background is white
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.of(context).pop(); // Implement back navigation
          },
        ),
        title: Text(
          'Earn More Winning Game Tokens',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Earn Winning Game Token by playing games with your free games tokens.',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: _darkerGreyText,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),

            // Top Flow Diagram
            _buildFlowDiagram(
              startIconPath: 'assets/g_logo1.png', // Assuming asset path for blue token
              buttonText: 'Games',
              endIconPath: 'assets/g_logo2.png', // Assuming asset path for blue token
              buttonColor: _greyButtonColor, // Grey button
              textColor: _darkerGreyText,
              onButtonPressed: () {
                // Handle games button press
              },
            ),
            const SizedBox(height: 30),

            // Main Green Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _lightGreenBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Use your Winning game tokens in two ways:',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _darkerGreyText,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ///Play Now
                  _buildNumberedSection(
                    number: '1.',
                    text: 'Play games with your Winning Games Token and earn more Winning Game Tokens.',
                    children: [
                      _buildFlowDiagram(
                        startIconPath: 'assets/g_logo1.png',
                        buttonText: 'Games',
                        endIconPath: 'assets/g_logo2.png',
                        buttonColor: _greyButtonColor,
                        textColor: _darkerGreyText,
                        onButtonPressed: () {
                        },
                      ),
                      const SizedBox(height: 15),
                      Center(
                        child: _buildActionButton(
                          label: 'Play Now',
                          color: _primaryGreen,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => GameDashboardScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30), // Space between two ways

                  // Way 2: Spin the Wheel
                  _buildNumberedSection(
                    number: '2.',
                    text: 'Spin the wheel with Winning Game Tokens and win Cash Prizes.',
                    children: [
                      _buildFlowDiagram(
                        startIconPath: 'assets/g_logo1.png', // Assuming green token asset
                        buttonText: null, // No button in this flow
                        centerWidget: Image.asset('assets/spin.png', width: 100, height: 100), // Assuming wheel icon
                        endIconPath: 'assets/money.png', // Assuming cash stack asset
                        onButtonPressed: () { /* No button to press */ },
                      ),
                      const SizedBox(height: 15),
                      Center(
                        child: _buildActionButton(
                          label: 'Spin Now',
                          color: _darkGreenText,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SpinWinScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Helper method to build the flow diagram (Icon -> Arrow -> Widget -> Arrow -> Icon)
  Widget _buildFlowDiagram({
    required String startIconPath,
    String? buttonText,
    Widget? centerWidget, // Can be a button or another widget like a wheel
    required String endIconPath,
    Color? buttonColor,
    Color? textColor,
    required VoidCallback onButtonPressed,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(startIconPath, width: 45, height: 45), // Start Icon
        const SizedBox(width: 8),
        Icon(Icons.arrow_right_alt, color: _arrowColor, size: 30), // Arrow
        const SizedBox(width: 8),
        centerWidget ?? // Use centerWidget if provided, otherwise a button
            FilledButton(
              onPressed: onButtonPressed,
              style: FilledButton.styleFrom(
                backgroundColor: buttonColor,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                buttonText ?? '',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
        const SizedBox(width: 8),
        Icon(Icons.arrow_right_alt, color: _arrowColor, size: 30), // Arrow
        const SizedBox(width: 8),
        Image.asset(endIconPath, width: 45, height: 45), // End Icon
      ],
    );
  }

  // Helper method to build a numbered section
  Widget _buildNumberedSection({
    required String number,
    required String text,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              number,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _darkerGreyText,
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                text,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: _darkerGreyText,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        // Add children widgets (e.g., flow diagram and button)
        ...children,
      ],
    );
  }

  // Helper method to build a standard action button
  Widget _buildActionButton({
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}