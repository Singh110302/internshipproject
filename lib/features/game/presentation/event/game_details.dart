import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/models/game_event.dart';
import '../../../../core/state/app_state.dart';
import 'game_event_screen.dart';
import 'game_event_trade_screen.dart';

class GameDetailsScreen extends StatelessWidget {
  const GameDetailsScreen({
    super.key,
    required this.gameEvent,
  });

  final GameEvent gameEvent;

  @override
  Widget build(BuildContext context) {
    // Using the provided gameEvent instead of mock data
    final events = [gameEvent];


    return Scaffold(
      backgroundColor: const Color(0xFFF7FDF7),
      body: Column(
        children: [
          // Header and LIVE status
          Material(
            elevation: 2,
            child: Container(
              width: double.infinity,
              height: 140,
              decoration: const BoxDecoration(
                color: Color(0xFFD5F5DD),
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(18), topRight: Radius.circular(18)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 12, right: 10, top: 30, bottom: 0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_rounded, color: Colors.black, size: 22),
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          "DUR Vs HAM",
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0B5B29),
                              fontSize: 18),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(left: 28, right: 28, bottom: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('DUR', style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                          color: Color(0xFF0B5B29),
                        )),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                          decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(7)),
                          child: Text('LIVE', style: GoogleFonts.poppins(
                            color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13,
                          )),
                        ),
                        Text('HAM', style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                          color: Color(0xFF0B5B29),
                        )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Score and status bar
          SizedBox(height: 13),
          Container(
            color: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left-side: Flag + Score
                Row(
                  children: [
                    Image.asset('assets/game/flag1.png', width: 28, height: 18), // Use your DUR flag asset path
                    const SizedBox(width: 10),
                    Text(
                      "31/2", // Team A score
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "(4.5)", // Overs
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w400,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                // Center: LIVE label
                Text(
                  "LIVE",
                  style: const TextStyle(
                      color: Color(0xFF39CF69), // Green
                      fontWeight: FontWeight.w700,
                      fontSize: 16),
                ),
                Row(
                  children: [
                    Text(
                      "Yet To Bat",
                      style: const TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                          fontSize: 14),
                    ),
                    const SizedBox(width: 10),
                    Image.asset('assets/game/flag2.png', width: 28, height: 18), // Use your HAM flag asset path
                  ],
                ),
              ],
            ),
          ),

          // Tabs
          Container(
            color: Color(0xFF42C968),
            child: DefaultTabController(
              length: 2,
              child: TabBar(
                indicatorColor: const Color(0xFF42C968),
                labelColor: Colors.black,
                unselectedLabelColor: const Color(0xFF8A8D92),
                tabs: const [
                  Tab(icon: Icon(Icons.store, color: Color(0xFF0B5B29)), text: 'Market'),
                  Tab(icon: Icon(Icons.work, color: Color(0xFF0B5B29)), text: 'Portfolio'),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal:40, vertical: 14),
            color: Color(0xFFD5F5DD),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _Chip(label: "All", selected: true),
                  _Chip(label: "My Trades"),
                  _Chip(label: "Match"),
                  _Chip(label: "Over"),
                  // Add more filters if needed
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];
                return GameEventCard(
                  event: event,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => GameEventScreen(eventId: event.id),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}



// Custom Chip
class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  const _Chip({required this.label, this.selected = false});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF42C968) : const Color(0xFFF1F6F2),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color:  Color(0xFF42C968)),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: selected ? Colors.white : Colors.black87,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}


class GameEventCard extends StatelessWidget {
  const GameEventCard({
    super.key,
    required this.event,
    required this.onTap,
  });

  final GameEvent event;
  final VoidCallback onTap;

  Future<void> _showTradeSheet(
      BuildContext context, [
        GameDirection? direction,
      ]) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final bottomInset = MediaQuery.of(sheetContext).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: FractionallySizedBox(
            heightFactor: 0.92,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: GameEventTradeScreen(
                eventId: event.id,
                initialDirection: direction,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 6,
      shadowColor: Colors.black.withOpacity(0.2),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFE9FDE9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Color(0xFFDBE6FF)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.match,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF09580C),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 6,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Image.asset(
                                height: 20,
                                width: 20,
                                'assets/icons/Qestion.png',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                event.question,
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF09580C),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            height: 15,
                            width: 15,
                            'assets/icons/Group.png',
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${event.traders} Traders',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF09580C),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _ActionButton(
                      color: const Color(0xFF078FFF),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Yes ', style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          )),
                          Image.asset('assets/game/g_logo_new.png', width: 20, height: 20),
                          const SizedBox(width: 2),
                          Text('${event.priceYes.toStringAsFixed(1)}',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      onPressed: () => _showTradeSheet(context, GameDirection.yes),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _ActionButton(
                      color: const Color(0xFFCB3157),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('No ', style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          )),
                          Image.asset('assets/game/g_logo_new.png', width: 20, height: 20,),
                          const SizedBox(width: 2),
                          Text('${event.priceYes.toStringAsFixed(1)}',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      onPressed: () => _showTradeSheet(context, GameDirection.no),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset('assets/game/g_logo_new.png', width: 20, height: 20),
                      const SizedBox(width: 2),
                      Text(
                        '${event.priceYes.toStringAsFixed(1)} → ',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF09580C),
                        ),
                      ),
                      Image.asset('assets/game/g_logo_new.png', width: 20, height: 20),
                      const SizedBox(width: 2),
                      Text(
                        '10',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF09580C),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset('assets/game/g_logo_new.png', width: 20, height: 20),
                      const SizedBox(width: 2),
                      Text(
                        '${event.priceNo.toStringAsFixed(1)} → ',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF09580C),
                        ),
                      ),
                      Image.asset('assets/game/g_logo_new.png', width: 20, height: 20),
                      const SizedBox(width: 2),
                      Text(
                        '10',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF09580C),
                        ),
                      ),
                    ],
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}


class _ActionButton extends StatelessWidget {
  final Color color;
  final Widget child;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.color,
    required this.child,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 5,
      borderRadius: BorderRadius.circular(10),
      shadowColor: color.withOpacity(0.4),
      clipBehavior: Clip.antiAlias,
      color: Color(0xFF006FBF),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onPressed,
        child: Ink(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Center(child: child),
        ),
      ),
    );
  }
}



