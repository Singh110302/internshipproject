import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prontow_flutter_app/features/game/presentation/more/game_leaderboard_screen.dart';
import 'package:prontow_flutter_app/features/game/presentation/more/how_to_play.dart';
import 'package:prontow_flutter_app/features/game/presentation/more/opino_rules.dart';

import '../gamezone/game_dashboard_screen.dart';

class MoreOptionScreen extends StatelessWidget {
  const MoreOptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            // Ensure navigating back to the main Game dashboard.
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => GameDashboardScreen()),
              (route) => false,
            );
          },
        ),
        title:  Text(
          "More",
          style: GoogleFonts.poppins(
            color: Color(0xFF217216),
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
        titleSpacing: 4,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          _MoreOptionCard(
          assetIcon: 'assets/icons/games/leaderboard.png',
            iconBg: const Color(0xFF69CA6D),
            title: 'Leaderboard',
            subtitle: 'Top And Win Exciting Prizes',
            onTap: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) =>GameLeaderboardScreen()),
                    (route) => false,
              );
            },
          ),
          _MoreOptionCard(
            assetIcon: 'assets/icons/games/htp.png',
            iconBg: const Color(0xFF69CA6D),
            title: 'How To Play',
            subtitle: '',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => HowToPlayScreen()),
              );
            },
          ),
          _MoreOptionCard(
            assetIcon: 'assets/icons/games/whistle.png',
            iconBg: const Color(0xFF69CA6D),
            title: 'Opinio Rules',
            subtitle: 'Terms And Conditions',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => OpinioRulesScreen()),
              );
            },
          ),
          _MoreOptionCard(
            assetIcon: 'assets/icons/games/play.png',
            iconBg: const Color(0xFF69CA6D),
            title: 'Play History',
            subtitle: '',
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _MoreOptionCard extends StatelessWidget {
  final String assetIcon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MoreOptionCard({
    required this.assetIcon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE9FDE9), // Card background
        borderRadius: BorderRadius.circular(9), // match InkWell borderRadius
        border: Border.all(
          color: Colors.grey.shade300, // Use your desired grey color
          width: 1, // Adjust border width here
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency, // ensures ripple is still visible
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  width: 54,
                  height: 54,
                  child: Image.asset(
                    assetIcon,
                    width: 30,
                    height: 30,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF08570B),
                        ),
                      ),
                      if (subtitle.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            subtitle,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF08570B),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 24,
                  color: Color(0xFF237A30),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
