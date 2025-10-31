import 'package:flutter/material.dart';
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
        title: const Text(
          "More",
          style: TextStyle(
            color: Color(0xFF217216),
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
        titleSpacing: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        children: [
          _MoreOptionCard(
            icon: Icons.leaderboard,
            iconBg: const Color(0xFF7DE281),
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
            icon: Icons.play_circle_outline,
            iconBg: const Color(0xFF82E2B0),
            title: 'How To Play',
            subtitle: '',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => HowToPlayScreen()),
              );
            },
          ),
          _MoreOptionCard(
            icon: Icons.sports,
            iconBg: const Color(0xFFBFEFA9),
            title: 'Opinio Rules',
            subtitle: 'Terms And Conditions',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => OpinioRulesScreen()),
              );
            },
          ),
          _MoreOptionCard(
            icon: Icons.celebration,
            iconBg: const Color(0xFFBFEFA9),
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
  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MoreOptionCard({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      color: const Color(0xFFF0FFF2),
      elevation: 0.5,
      margin: const EdgeInsets.symmetric(vertical: 7),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                width: 44,
                height: 44,
                child: Icon(
                  icon,
                  size: 28,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF217216),
                      ),
                    ),
                    if (subtitle.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF237A30),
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
    );
  }
}
