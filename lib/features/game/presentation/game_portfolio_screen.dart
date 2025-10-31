import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'gamezone/game_dashboard_screen.dart';

const Color _primaryGreen = Color(0xFF55B32A);
const Color _lightGreen = Color(0xFFE8F7E4);
const Color _cardBorderColor = Color(0xFF69CA6D);
const Color _unmatchedOrange = Color(0xFFF09355);

class GamePortfolioScreen extends StatelessWidget {
  const GamePortfolioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mockActiveTrades = [
      GameTrade(
          eventName: 'Who Will Win The Toss (MI vs CSK)',
          stake: 10.0,
          currentValue: 19.0,
          direction: GameDirection.yes,
          status: 'Unmatched'),
      GameTrade(
          eventName: 'Will team A score above 150 points in final quarter',
          stake: 25.0,
          currentValue: 20.0,
          direction: GameDirection.no,
          status: 'Matched'),
    ];
    final mockClosedTrades = [
      GameTrade(
          eventName: 'Closed Market Event 1 (Final Result)',
          stake: 50.0,
          currentValue: 65.0,
          direction: GameDirection.yes,
          status: 'Closed'),
      GameTrade(
          eventName: 'Closed Market Event 2 (Daily Stock)',
          stake: 30.0,
          currentValue: 20.0,
          direction: GameDirection.no,
          status: 'Closed'),
    ];

    final activeTrades = mockActiveTrades;
    final closedTrades = mockClosedTrades;


    final totalInvested = activeTrades.fold<double>(
      0,
          (sum, trade) => sum + trade.stake,
    );
    // Calculate current market value of active trades
    final currentMarketValue = activeTrades.fold<double>(
        0, (sum, trade) => sum + (trade.currentValue ?? trade.stake));

    final liveGains = currentMarketValue - totalInvested;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => GameDashboardScreen()),
              );
            },
            color: Colors.black,
          ),
          centerTitle: false,
          title: Text(
            'My Portfolio',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w500, color: Color(0xFF09580C),
            fontSize: 16),
          ),
        ),
        body: Column(
          children: [
            const _CustomTabBar(),
            Expanded(
              child: TabBarView(
                children: [
                  _ActivePortfolioTab(
                    trades: activeTrades,
                    invested: totalInvested,
                    gains: liveGains,
                  ),
                  _ClosedPortfolioTab(trades: closedTrades),
                ],
              ),
            ),
          ],
        ),

      ),
    );
  }
}


class _CustomTabBar extends StatelessWidget {
  const _CustomTabBar();

  @override
  Widget build(BuildContext context) {
    // Get the TabController provided by DefaultTabController
    final TabController controller = DefaultTabController.of(context);
    final tabs = const ['Active', 'Closed'];


    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        return Container(
          height: 60,
          color: _primaryGreen, // Solid green background for the tab area
          child: TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 4,
            indicatorPadding: EdgeInsets.zero,
            labelPadding: EdgeInsets.zero,
            indicatorSize: TabBarIndicatorSize.label,
            tabs: tabs.asMap().entries.map((entry) {
              final index = entry.key;
              final text = entry.value;
              final isSelected = controller.index == index;

              return Tab(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.transparent : _primaryGreen,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        index == 0
                            ? Icons.accessibility_new_rounded
                            : Icons.close_rounded,
                        size: 18,
                        color: isSelected ? Colors.black : Colors.white,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        text,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: isSelected ? Colors.black : Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}


class _ActivePortfolioTab extends StatelessWidget {
  const _ActivePortfolioTab({
    required this.trades,
    required this.invested,
    required this.gains,
  });

  final List<GameTrade> trades;
  final double invested;
  final double gains;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SUMMARY CARD
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _lightGreen,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color:Color(0xFF69CA6D)),
            ),
            child:Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _SummaryItem(
                  label: 'Investment',
                  value: invested,
                  color: Colors.black,
                  prefixWidget: Padding(
                    padding: const EdgeInsets.only(right: 2.0),
                    child: Image.asset(
                      'assets/g_logo.png',
                      width: 14,
                      height: 14,
                    ),
                  ),
                ),
                Container(
                    width: 1, height: 40, color: _primaryGreen.withOpacity(0.4)),
                _SummaryItem(
                  label: 'Live Gains',
                  value: gains,
                  color: _primaryGreen,
                  // No prefix for gains or use a logo if desired
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Text(
            'Activity Trade',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 30),
          if (trades.isEmpty)
            const _EmptyPlaceholder(message: 'No active trades right now.')
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.only(bottom: 24),
                itemBuilder: (context, index) {
                  final trade = trades[index];
                  return _TradeCard(trade: trade, showExit: true);
                },
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemCount: trades.length,
              ),
            ),
        ],
      ),
    );
  }
}


class _ClosedPortfolioTab extends StatelessWidget {
  const _ClosedPortfolioTab({required this.trades});

  final List<GameTrade> trades;

  @override
  Widget build(BuildContext context) {
    final invested = trades.fold<double>(0, (sum, trade) => sum + trade.stake);
    final returns = trades.fold<double>(
      0,
          (sum, trade) => sum + (trade.currentValue ?? trade.stake),
    );
    final realizedGains = returns - invested;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SUMMARY CARD for Closed Trades
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _lightGreen,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _primaryGreen.withOpacity(0.5)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _SummaryItem(
                  label: 'Invested',
                  value: invested,
                  color: Colors.black,
                  prefixWidget: Padding(
                    padding: const EdgeInsets.only(right: 2.0),
                    child: Image.asset(
                      'assets/g_logo.png',
                      width: 14,
                      height: 14,
                    ),
                  ),
                ),
                Container(
                    width: 1, height: 40, color: _primaryGreen.withOpacity(0.4)),
                _SummaryItem(
                  label: 'Returns',
                  value: realizedGains,
                  color: realizedGains >= 0 ? _primaryGreen : const Color(0xFFE05263),
                  prefixWidget: Padding(
                    padding: const EdgeInsets.only(right: 2.0),
                    child: Image.asset(
                      'assets/g_logo.png',
                      width: 14,
                      height: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Closed Trades',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 12),
          if (trades.isEmpty)
            const _EmptyPlaceholder(message: 'No closed trades yet.')
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.only(bottom: 24),
                itemBuilder: (context, index) {
                  final trade = trades[index];
                  return _TradeCard(trade: trade, showExit: false);
                },
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemCount: trades.length,
              ),
            ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final dynamic value;
  final Color color;
  final Widget? prefixWidget;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.color,
    this.prefixWidget,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 7),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (prefixWidget != null) prefixWidget!,
            Text(
              "$value",
              style: TextStyle(
                  color: color, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
      ],
    );
  }
}



class _TradeCard extends StatelessWidget {
  const _TradeCard({required this.trade, required this.showExit, super.key});

  final GameTrade trade;
  final bool showExit;

  @override
  Widget build(BuildContext context) {
    final bool isGain = (trade.currentValue ?? trade.stake) > trade.stake;
    final gainValue = (trade.currentValue ?? trade.stake) - trade.stake;
    final gainColor = isGain ? _primaryGreen : const Color(0xFFE05263);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _lightGreen,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top: Event title row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Event left icon (YouTube-like)
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: Center(
                  child: Image.asset(
                    'assets/icons/y_logo.png', // Replace with your own asset
                    width: 30,
                    height: 30,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  trade.eventName,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Color(0xFF09580C),
                  ),
                ),
              ),
              // "Yes" blue rounded badge
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: const Color(0xFF3587C0),
                ),
                child: Image.asset('assets/icons/yes_logo.png'),
                ),
            ],
          ),

          // Divider line
          Container(
            width: double.infinity,
            height: 2,
            margin: const EdgeInsets.only(top: 16, bottom: 10),
            color: _cardBorderColor.withOpacity(0.3),
          ),

          // Bottom row: Investment, Gain
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    "Investment ",
                    style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.w400),
                  ),
                  Image.asset(
                    'assets/g_logo.png',
                    width: 20,
                    height: 20,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    ' ${trade.stake.toStringAsFixed(1)}',
                    style: GoogleFonts.poppins(fontSize: 17, color: Colors.black, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              Row(
                children: [
                  // Arrow gain/loss
                  Icon(
                    isGain ? Icons.arrow_drop_up_outlined : Icons.arrow_drop_down,
                    color: gainColor,
                    size: 30,
                  ),
                  Image.asset(
                    'assets/g_logo.png',
                    width: 20,
                    height: 20,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    gainValue.abs().toStringAsFixed(0),
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: gainColor,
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








// Placeholder for GameDirection enum
enum GameDirection { yes, no }

// Placeholder for GameTrade model
class GameTrade {
  final String eventName;
  final double stake;
  final double? currentValue;
  final GameDirection direction;
  final String status;

  GameTrade({
    required this.eventName,
    required this.stake,
    this.currentValue,
    required this.direction,
    required this.status,
  });
}

// Placeholder for EmptyPlaceholder, using the original definition
class _EmptyPlaceholder extends StatelessWidget {
  const _EmptyPlaceholder({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 54, color: _primaryGreen),
            const SizedBox(height: 12),
            Text(
              message,
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
