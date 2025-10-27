import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Color _mainGreen = Color(0xFF4CAF50);
const Color _darkGreen = Color(0xFF1B5E20);
const Color _maxLabelGreen = Color(0xFFDAFFDD);
const Color _infoGrey = Color(0xFF616161);


Widget _buildBorderedItem(Widget child) {
  return Container(
    // Added padding inside the border
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    decoration: BoxDecoration(
      border: Border.all(color: _maxLabelGreen, width: 1.5),
      // Use a smaller radius for a tighter, pill-like look, as seen in the image's overall style
      borderRadius: BorderRadius.circular(100),
    ),
    child: child,
  );
}

Widget _buildWinningsChip(String balance) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: _maxLabelGreen,
      borderRadius: BorderRadius.circular(100),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/money.png', width: 20, height: 20),
        const SizedBox(width: 6),
        Text(
          'Winnings balance Rs.$balance',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _darkGreen,
          ),
        ),
      ],
    ),
  );
}

class ConvertToCreditsScreen extends StatelessWidget {
  const ConvertToCreditsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Convert to Shopping Credits',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 30),
                  _buildWinningsChip('218'),
                  const SizedBox(height: 50),

                  // Amount Display (Rs. 100)
                  Text(
                    '₹ 100',
                    style: GoogleFonts.poppins(
                      fontSize: 60,
                      fontWeight: FontWeight.w700,
                      color: _darkGreen,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Container(
                    width: 300,
                    height: 3,
                    color:_maxLabelGreen,
                  ),
                  const SizedBox(height: 40),

                  // Conversion Flow
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Winnings icon and amount
                      _buildBorderedItem(
                         Row(
                          children: [
                            Image.asset('assets/money.png', width: 30, height: 30),
                            const SizedBox(width: 5),
                            Text('₹ 100', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: _darkGreen)),
                          ],
                        ),
                      ), // Placeholder


                      const SizedBox(width: 10),
                      const Icon(Icons.arrow_right_alt, color: _infoGrey, size: 24),
                      const SizedBox(width: 10),

                      // Shopping Credit icon and amount
                      _buildBorderedItem(
                         Row(
                          children: [
                            Image.asset('assets/icons/prontow_coin.png', width: 30, height: 30),
                            const SizedBox(width: 5),
                            Text('100', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: _darkGreen)),
                          ],
                        ),
                      ), // Placeholder


                      const SizedBox(width: 10),
                      const Text('+', style: TextStyle(color: _infoGrey, fontSize: 24)),
                      const SizedBox(width: 10),

                      // FREE Game Token Chip
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(color: _mainGreen, width: 1.5),
                        ),
                        child: Row(
                          children: [
                            Image.asset('assets/g_logo.png', width: 25, height: 25), // Placeholder
                            const SizedBox(width: 4),
                            Text('100', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: _darkGreen)),
                            const SizedBox(width: 5),
                            Text(
                              'FREE',
                              style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: _mainGreen),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Bottom Swipe to Convert Button (Simulated)
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                color: _darkGreen,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Swipable Icon Placeholder
                  Container(
                    width: 50,
                    height: 50,
                    decoration: const BoxDecoration(
                      color: Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Image.asset('assets/icons/prontow_coin.png', width: 60, height: 60), // Placeholder
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.white70, size: 24),
                  const Icon(Icons.chevron_right, color: Colors.white, size: 24),
                  const SizedBox(width: 20),
                  Text(
                    'SWIPE TO CONVERT',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(width: 20),
                  const Icon(Icons.chevron_right, color: Colors.white70, size: 24),
                  const Icon(Icons.chevron_right, color: Colors.white, size: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}