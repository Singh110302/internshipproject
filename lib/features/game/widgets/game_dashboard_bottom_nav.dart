import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Color _primaryDark = Color(0xFF1A5A0A);
const Color _inactiveIconColor = Color(0xFFC0C0C0);

class GameDashboardBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const GameDashboardBottomNav({
    Key? key,
    required this.currentIndex,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: SizedBox(
        height: 90,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              height: 64,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.grey.shade300, width: 1.2),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _NavButton(
                    assetIconPath: 'assets/home_icon.png',
                    label: 'Home',
                    isActive: currentIndex == 0,
                    onTap: () => onTap(0),
                  ),
                  _NavButton(
                    assetIconPath: 'assets/portfolio.png',
                    label: 'Portfolio',
                    isActive: currentIndex == 1,
                    onTap: () => onTap(1),
                  ),
                  const SizedBox(width: 40),
                  _NavButton(
                    assetIconPath: 'assets/wallet_das.png',
                    label: 'Wallet',
                    isActive: currentIndex == 3,
                    onTap: () => onTap(3),
                  ),
                  _NavButton(
                    assetIconPath: 'assets/more.png',
                    label: 'More',
                    isActive: currentIndex == 4,
                    onTap: () => onTap(4),
                  ),
                ],
              ),
            ),
            Positioned(
              top:0,
              left: 10,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: () => onTap(2),
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF1E1F24),
                        ),
                        child: Center(
                          child: Image.asset(
                            'assets/game/g_logo_new.png',
                            width: 40,
                            height: 40,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Game',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _primaryDark,
                        ),
                      ),
                    ],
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

class _NavButton extends StatelessWidget {
  final String? assetIconPath;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavButton({
    Key? key,
    this.assetIconPath,
    required this.label,
    required this.isActive,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color color = isActive ? _primaryDark : _inactiveIconColor;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (assetIconPath != null)
            Image.asset(
              assetIconPath!,
              width: 20,
              height: 20,
              color: color,
              colorBlendMode: BlendMode.srcIn,
            )
          else
            Icon(Icons.circle, size: 28, color: color),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
