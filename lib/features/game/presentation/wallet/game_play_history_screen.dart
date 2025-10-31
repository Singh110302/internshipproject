import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Color _primaryGreen = Color(0xFF09580C);
const Color _headerDivider = Color(0xFF54C26A);
const Color _cardBackground = Color(0xFFE9FFE4);
const Color _cardAccent = Color(0xFF63C56E);

class GamePlayHistoryScreen extends StatelessWidget {
  const GamePlayHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const stats = [
      _HistoryStat(
        label: 'Event Played',
        value: '7',
        iconAsset: 'assets/icons/games/puzzle.png',
        useBadge: true,
      ),
      _HistoryStat(
        label: 'Event Won',
        value: '1',
        iconAsset: 'assets/icons/games/crown.png',
        useBadge: true,
      ),
      _HistoryStat(
        label: 'Total Winnings',
        value: '₹ 18.40',
        iconAsset: 'assets/icons/games/party.png',
        useBadge: false,
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.all(12),
          child: _RoundIconButton(
            icon: Icons.arrow_back_rounded,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        title: Text(
          'Playing History',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: _primaryGreen,
          ),
        ),
      ),
      body: SafeArea(
        bottom: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ///Column which ahve text Playing History
            SizedBox(height: 20),
            Container(height: 2, color: _headerDivider),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: _cardBackground,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    offset: const Offset(0, 2),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Text(
                'Playing History',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: _primaryGreen,
                ),
              ),
            ),
            Container(height: 2, color: _headerDivider),

            ///Remaining Items
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
                child: Column(
                  children: [
                    ...stats.map(
                      (stat) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _HistoryTile(stat: stat),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.stat});

  final _HistoryStat stat;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, 8),
            blurRadius: 18,
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 84,
              height: 40,
              decoration: const BoxDecoration(
                color: _cardAccent,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(80),
                  bottomRight: Radius.circular(18),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Color(0xFF69CA6D),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Image.asset(stat.iconAsset, fit: BoxFit.contain,),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Text(
                    stat.label,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF08570B),
                    ),
                  ),
                ),
                stat.useBadge
                    ? Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFF0FFF3), Color(0xFFC9F0CB)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          stat.value,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: _primaryGreen,
                          ),
                        ),
                      )
                    : Text(
                        stat.value,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _primaryGreen,
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 1,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(icon, color: Colors.black, size: 18),
        ),
      ),
    );
  }
}

class _HistoryStat {
  const _HistoryStat({
    required this.label,
    required this.value,
    required this.iconAsset,
    required this.useBadge,
  });

  final String label;
  final String value;
  final String iconAsset;
  final bool useBadge;
}
