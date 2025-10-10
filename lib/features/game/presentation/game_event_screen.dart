import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart';
import 'game_event_trade_screen.dart' hide GameDirection, AppState, GameEvent;

const Color _primaryGreen = Color(0xFF0B5B29);
const Color _yesBlue = Color(0xFF1F8CFF);
const Color _noRed = Color(0xFFE05263);
const Color _lightGreen = Color(0xFFE8F8EE);

class GameEventScreen extends StatefulWidget {
  const GameEventScreen({
    super.key,
    required this.eventId,
    this.initialTab = 0,
  });

  final String eventId;
  final int initialTab;

  @override
  State<GameEventScreen> createState() => _GameEventScreenState();
}

class _GameEventScreenState extends State<GameEventScreen> {

  @override
  void initState() {
    super.initState();

    // Schedule to show bottom sheet after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) {
          return DraggableScrollableSheet(
            initialChildSize: 0.8,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            expand: false,
            builder: (_, controller) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.greenAccent,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: GameEventTradeScreen(
                  eventId: widget.eventId,
                ),
              );
            },
          );
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final event = appState.gameEvents.firstWhere(
      (element) => element.id == widget.eventId,
    );
    final orderBookYes = appState.getOrderBookYes(widget.eventId);
    final orderBookNo = appState.getOrderBookNo(widget.eventId);

    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTab,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'Events',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
        ),
        body: Column(
          children: [
            _EventHeader(event: event),
            Container(
              color: Color(0xFF69CA6D),
              child: TabBar(
                indicatorColor: Colors.white,
                labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                unselectedLabelStyle: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                ),
                labelColor: _primaryGreen,
                unselectedLabelColor: Colors.black54,
                tabs: [
                  // 1. Activity Tab with Icon
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/icons/Vector.png', // <--- YOUR ASSET PATH HERE
                          height: 18, // Adjust size
                          width: 18,
                          // Use color property to match the labelColor/unselectedLabelColor
                          color: Colors.white, // Placeholder, will be managed by TabBar logic
                        ),
                        const SizedBox(width: 6),
                        const Text('Activity'),
                      ],
                    ),
                  ),

                  // 2. Order Book Tab with Icon
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/icons/book-open.png', // <--- YOUR ASSET PATH HERE
                          height: 18, // Adjust size
                          width: 18,
                          // Placeholder color
                          color: Colors.white,
                        ),
                        const SizedBox(width: 6),
                        const Text('Order Book'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _ActivityTab(event: event),
                  _OrderBookTab(
                    yesEntries: orderBookYes,
                    noEntries: orderBookNo, event: event,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => GameEventTradeScreen(
                              eventId: event.id,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _yesBlue,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Text(
                        'Yes ₹ ${event.priceYes.toStringAsFixed(1)}',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => GameEventTradeScreen(
                              eventId: event.id,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _noRed,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Text(
                        'No ₹ ${event.priceNo.toStringAsFixed(1)}',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

///MAtch Details
class _EventHeader extends StatelessWidget {
  const _EventHeader({required this.event});

  final GameEvent event;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: Color(0xFFE9FDE9),
        border: const Border(bottom: BorderSide(color: Color(0xFFE9EDF1))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(height: 30,
                  width: 30,
                  'assets/icons/game_logo.png'
              ),

          Text(
            event.match,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black54,
            ),
          ),
          Image.asset(height: 30,
              width: 30,
              'assets/icons/game_logo.png'
          ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            event.question,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityTab extends StatelessWidget {
  const _ActivityTab({required this.event});

  final GameEvent event;

  @override
  Widget build(BuildContext context) {
    TextStyle headingStyle = GoogleFonts.poppins(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: _primaryGreen,
    );

    TextStyle labelStyle = GoogleFonts.poppins(
      fontSize: 14,
      color: _primaryGreen,
      fontWeight: FontWeight.w400
    );
    TextStyle valueStyle = GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: _primaryGreen
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('About The Event', style: headingStyle),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Traders', style: labelStyle),
                    const SizedBox(height: 4),
                    Text('${event.traders}', style: valueStyle),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Volume', style: labelStyle),
                    const SizedBox(height: 4),
                    Text('${event.volume}', style: valueStyle),
                  ],
                ),
              ),
            ],
          )
,
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Started At', style: labelStyle),
                    const SizedBox(height: 4),
                    Text(
                      event.startedAt.toString().substring(0, 16),
                      style: valueStyle,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ending At', style: labelStyle),
                    const SizedBox(height: 4),
                    Text(
                      event.endsAt.toString().substring(0, 16),
                      style: valueStyle,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderBookTab extends StatelessWidget {
  const _OrderBookTab({required this.yesEntries, required this.noEntries,required this.event});

  final List<GameOrderBookEntry> yesEntries;
  final List<GameOrderBookEntry> noEntries;
  final GameEvent event;
  @override
  Widget build(BuildContext context) {
    TextStyle headingStyle = GoogleFonts.poppins(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: _primaryGreen,
    );

    TextStyle labelStyle = GoogleFonts.poppins(
        fontSize: 14,
        color: _primaryGreen,
        fontWeight: FontWeight.w400
    );
    TextStyle valueStyle = GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: _primaryGreen
    );
    final headerStyle = GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w600,
    );
    final cellStyle = GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w500,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE0E5EB)),
            ),
            child:  Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF078FFF), Color(0xFFCB3157)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      stops: [0.5, 0.5], // Half-and-half split
                    ),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFD7E4D9)),
                  ),
                  child: Row(
                    children: [
                      // YES Entries Section
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    'Price',
                                    style: headerStyle.copyWith(color: _yesBlue),
                                  ),
                                  const SizedBox(height: 6),
                                  ...List.generate(
                                    yesEntries.length,
                                        (i) => Column(
                                      children: [
                                        Padding(
                                          padding:
                                          const EdgeInsets.symmetric(vertical: 4),
                                          child: Text(
                                            yesEntries[i].price.toStringAsFixed(1),
                                            style: cellStyle,
                                          ),
                                        ),
                                        if (i != yesEntries.length - 1)
                                          const Divider(
                                            color: Colors.white,
                                            thickness: 1,
                                            height: 1,
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    'Qty at YES',
                                    style: headerStyle.copyWith(color: _yesBlue),
                                  ),
                                  const SizedBox(height: 6),
                                  ...List.generate(
                                    yesEntries.length,
                                        (i) => Column(
                                      children: [
                                        Padding(
                                          padding:
                                          const EdgeInsets.symmetric(vertical: 4),
                                          child: Text(
                                            yesEntries[i].quantity.toStringAsFixed(0),
                                            style: cellStyle,
                                          ),
                                        ),
                                        if (i != yesEntries.length - 1)
                                          const Divider(
                                            color: Colors.white,
                                            thickness: 1,
                                            height: 1,
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // NO Entries Section
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    'Price',
                                    style: headerStyle.copyWith(color: _noRed),
                                  ),
                                  const SizedBox(height: 6),
                                  ...List.generate(
                                    noEntries.length,
                                        (i) => Column(
                                      children: [
                                        Padding(
                                          padding:
                                          const EdgeInsets.symmetric(vertical: 4),
                                          child: Text(
                                            noEntries[i].price.toStringAsFixed(1),
                                            style: cellStyle,
                                          ),
                                        ),
                                        if (i != noEntries.length - 1)
                                          const Divider(
                                            color: Colors.white,
                                            thickness: 1,
                                            height: 1,
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    'Qty at NO',
                                    style: headerStyle.copyWith(color: _noRed),
                                  ),
                                  const SizedBox(height: 6),
                                  ...List.generate(
                                    noEntries.length,
                                        (i) => Column(
                                      children: [
                                        Padding(
                                          padding:
                                          const EdgeInsets.symmetric(vertical: 4),
                                          child: Text(
                                            noEntries[i].quantity.toStringAsFixed(0),
                                            style: cellStyle,
                                          ),
                                        ),
                                        if (i != noEntries.length - 1)
                                          const Divider(
                                            color: Colors.white,
                                            thickness: 1,
                                            height: 1,
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 30),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('About The Event', style: headingStyle),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Traders', style: labelStyle),
                        const SizedBox(height: 4),
                        Text('${event.traders}', style: valueStyle),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Volume', style: labelStyle),
                        const SizedBox(height: 4),
                        Text('${event.volume}', style: valueStyle),
                      ],
                    ),
                  ),
                ],
              )
              ,
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Started At', style: labelStyle),
                        const SizedBox(height: 4),
                        Text(
                          event.startedAt.toString().substring(0, 16),
                          style: valueStyle,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Ending At', style: labelStyle),
                        const SizedBox(height: 4),
                        Text(
                          event.endsAt.toString().substring(0, 16),
                          style: valueStyle,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
