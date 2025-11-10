
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../../core/models/game_event.dart';
import '../../../../core/state/app_state.dart';
import 'game_event_trade_screen.dart' hide AppState;
import '../../widgets/order_book_table.dart';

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
    // Subscribe to real-time orderbook updates when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appState = context.read<AppState>();
      appState.subscribeToOrderBook(widget.eventId);
    });
  }

  @override
  void dispose() {
    // Unsubscribe from orderbook updates when screen closes
    final appState = context.read<AppState>();
    appState.unsubscribeFromOrderBook(widget.eventId);
    super.dispose();
  }

  Future<void> _openTradeSheet(GameDirection direction) {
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
                top: Radius.circular(24),
              ),
              child: GameEventTradeScreen(
                eventId: widget.eventId,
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
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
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
            SizedBox(height: 10),
            _EventHeader(event: event),
            Container(
              color: Colors.white,
              child: TabBar(
                indicatorColor: Color(0xFF69CA6D),
                labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                unselectedLabelStyle: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                ),
                labelColor: _primaryGreen,
                unselectedLabelColor: Colors.black54,
                tabs: [

                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/icons/Vector.png',
                          height: 18,
                          width: 18,
                          color: Color(0xFF69CA6D),
                        ),
                        const SizedBox(width: 6),
                        const Text('Activity'),
                      ],
                    ),
                  ),

                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/icons/book-open.png',
                          height: 18,
                          width: 18,
                          // Placeholder color
                          color: Colors.grey,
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
                    noEntries: orderBookNo,
                    event: event,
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
                      onPressed: () => _openTradeSheet(GameDirection.yes),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _yesBlue,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Yes',style: GoogleFonts.poppins(
                              color: Colors.white
                          ),),
                          const SizedBox(width: 4),
                          Image.asset(
                            'assets/game/g_logo_new.png',
                            width: 18,
                            height: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${event.priceYes.toStringAsFixed(1)}',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _openTradeSheet(GameDirection.no),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _noRed,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'No',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Image.asset(
                            'assets/game/g_logo_new.png',
                            width: 18,
                            height: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${event.priceNo.toStringAsFixed(1)}',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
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
      height: 120,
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
              Image.asset(height: 34, width: 34, 'assets/icons/game_logo.png'),
               SizedBox(width: 4),
              Text(
                event.match,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
              ),
              SizedBox(width: 4),
              Image.asset(height: 34, width: 34, 'assets/icons/game_logo.png'),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            event.question,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: _primaryGreen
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
      fontWeight: FontWeight.w400,
    );
    TextStyle valueStyle = GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: _primaryGreen,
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
          ),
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
  const _OrderBookTab({
    required this.yesEntries,
    required this.noEntries,
    required this.event,
  });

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
      fontWeight: FontWeight.w400,
    );
    TextStyle valueStyle = GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: _primaryGreen,
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GameOrderBookTable(yesEntries: yesEntries, noEntries: noEntries),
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
              ),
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
