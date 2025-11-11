import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prontow_flutter_app/features/game/presentation/more/more_options.dart';

const Color _primaryGreen = Color(0xFF0B5B29);
const Color _highlightGreen = Color(0xFFE6FCE4);
const Color _dashGreen = Color(0xFF63C56E);
const Color _amountBlue = Color(0xFF1A73E8);

class GameLeaderboardScreen extends StatelessWidget {
  const GameLeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const leaders = [
      _LeaderboardEntry(
        rank: 1,
        name: 'QATCNS',
        amount: 46,
        isHighlighted: true,
      ),
      _LeaderboardEntry(rank: 1, name: 'QATCNS', amount: 46),
      _LeaderboardEntry(rank: 2, name: 'QATCNS', amount: 46),
      _LeaderboardEntry(rank: 1, name: 'QATCNS', amount: 46),
      _LeaderboardEntry(rank: 3, name: 'QATCNS', amount: 46),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, size: 20),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => MoreOptionScreen()),
            );
          },
          color: Colors.black,
        ),
        title: Text(
          'LeaderBoard',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 17,color: _primaryGreen),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Rules coming soon.',
                    style: GoogleFonts.poppins(),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF69CA6D),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(0.0),
                  bottomRight: Radius.circular(0.0),
                  topLeft: Radius.circular(20.0),
                  bottomLeft: Radius.circular(20.0),
                ),
              ),

              elevation: 2,
              padding: const EdgeInsets.symmetric(horizontal: 12 , vertical: 2),
              foregroundColor: Colors.white,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Rules',
                  style: GoogleFonts.poppins(
                    color: Colors.white, // White text
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: const Icon(
                    Icons.question_mark,
                    color: Color(0xFF69CA6D),
                    size: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 10),
          Container(
            color: Color(0xFFE9FDE9),
            width: double.infinity,
            height: 90,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      style: GoogleFonts.poppins(
                        color: Colors.white, // White text
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      dropdownColor: const Color(0xFF63C56E),
                      iconEnabledColor: Colors.white,
                      iconSize: 30.0,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFF69CA6D),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 2,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      value: 'T20 World Cup',
                      items: const [
                        DropdownMenuItem(
                          value: 'T20 World Cup',
                          child: Text('T20 World Cup'),
                        ),
                        DropdownMenuItem(value: 'IPL', child: Text('IPL')),
                      ],
                      onChanged: (_) {},
                    ),
                  ),
                ],
              ),
            ),
          ),
          Column(
            children: [
              Image.asset(
                'assets/icons/games/leaderboard_bg.png',
                width: double.infinity,
                fit: BoxFit.fill,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              itemCount: leaders.length,
              itemBuilder: (context, index) {
                final entry = leaders[index];
                final isLast = index == leaders.length - 1;
                return Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
                  child: _LeaderboardTile(entry: entry, isLast: isLast),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaderboardEntry {
  const _LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.amount,
    this.isHighlighted = false,
  });

  final int rank;
  final String name;
  final double amount;
  final bool isHighlighted;
}

class _LeaderboardTile extends StatelessWidget {
  const _LeaderboardTile({required this.entry, required this.isLast});

  final _LeaderboardEntry entry;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    if (entry.isHighlighted) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: _highlightGreen,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _dashGreen, width: 1.4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: _LeaderboardRow(entry: entry, highlight: true),
      );
    }

    return Column(
      children: [
        _LeaderboardRow(entry: entry, highlight: false),
        if (!isLast) ...[const SizedBox(height: 12), const _DashedDivider()],
      ],
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  const _LeaderboardRow({required this.entry, required this.highlight});

  final _LeaderboardEntry entry;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: highlight ? Colors.white : const Color(0xFFEAEAEA),
            borderRadius: BorderRadius.circular(6)
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                height: 40,
                width: 40,
                'assets/icons/games/tshirt1.png',
              ),
            ],
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    entry.name,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _primaryGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '₹ ${entry.amount.toStringAsFixed(0)}',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _amountBlue,
                ),
              ),
            ],
          ),
        ),
        Text(
          entry.rank.toString(),
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: _primaryGreen,
          ),
        ),
      ],
    );
  }
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 8.0;
        const dashSpace = 6.0;
        final dashCount = (constraints.maxWidth / (dashWidth + dashSpace))
            .floor();
        return Row(
          children: List.generate(
            dashCount,
            (index) => Container(
              width: dashWidth,
              height: 1.3,
              margin: EdgeInsets.only(
                right: index == dashCount - 1 ? 0 : dashSpace,
              ),
              color: _dashGreen,
            ),
          ),
        );
      },
    );
  }
}
