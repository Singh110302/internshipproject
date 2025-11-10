import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prontow_flutter_app/features/game/presentation/gamezone/spin_wheel.dart';
import '../../../dashboard/presentation/home_screen.dart';
import 'game_dashboard_screen.dart';


class GameZoneScreen extends StatelessWidget {
  const GameZoneScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => HomeScreen()),
                    (route) => false, // Remove all previous routes
              );
            },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(top: 18.0, right: 20.0),
            child: Row(
              children: [
                _WalletBadge(
                  icon: 'assets/g_logo1.png',
                  count: 500,
                ),
                _WalletBadge(
                  icon: 'assets/g_logo2.png', // replace with your asset
                  count: 218,
                ),
              ],
            ),
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const SizedBox(height: 16),

          // Green Welcome Banner
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(vertical: 14),
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: const LinearGradient(
                colors: [Color(0xFF70C650), Color(0xFF1BA158)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                Text.rich(
                  TextSpan(
                    text: "Welcome To ",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
            children: [
            TextSpan(
            text: 'PRONTOW',
            style: GoogleFonts.poppins(
              fontSize: 18, // Slightly larger for emphasis
              fontWeight: FontWeight.w700,
              color: Color(0xFF08570B), // Darker for emphasis
            ),
          ),
            ]
            ),
          ),
                Text(
                  "Free2Play Fame Zone",
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.w600
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                // Spin The Wheel
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => SpinWinScreen()), // Replace with your screen
                      );
                    },
                    child: _GameFeatureCard(
                      asset: 'assets/game/spin1.png', // replace with your asset
                      label: 'Spin The Wheel',
                    ),
                  ),
                ),
                const SizedBox(width: 18),
                // Opin.io
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => GameDashboardScreen()), // Replace with your screen
                      );
                    },
                    child: _GameFeatureCard(
                      asset: 'assets/game/cricket.png', // replace with your asset
                      label: 'Opinio',
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          // More Games Banner
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1DA458),
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Text(
                    'More Games',
                    style:GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        'Coming Soon',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_right_alt, color: Colors.white, size: 24),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Spacer to push content up
          const Expanded(child: SizedBox()),
        ],
      ),

    );
  }
}

class _GameFeatureCard extends StatelessWidget {
  final String asset;
  final String label;
  const _GameFeatureCard({required this.asset, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 135,
      decoration: BoxDecoration(
        color: const Color(0xFF53BD72),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            asset,
            width: 60,
            height: 60,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              color: Colors.white,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletBadge extends StatelessWidget {
  final String icon;
  final int count;
  const _WalletBadge({required this.icon, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(icon, width: 40, height: 40),
        Text(
          count.toString(),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF2AA85D),
            fontSize: 18,
          ),
        )
      ],
    );
  }
}
