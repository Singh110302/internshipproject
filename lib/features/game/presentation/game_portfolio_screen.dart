import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart';

const Color _primaryGreen = Color(0xFF55B32A);
const Color _lightGreen = Color(0xFFE8F7E4);
const Color _cardBorderColor = Color(0xFF69CA6D);
const Color _unmatchedOrange = Color(0xFFF09355);

class GamePortfolioScreen extends StatelessWidget {
  const GamePortfolioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // --- MOCK DATA START ---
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
    // --- MOCK DATA END ---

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
            onPressed: () => Navigator.of(context).pop(),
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
        bottomNavigationBar: const _BottomNavBarPlaceholder(),
      ),
    );
  }
}

// --- CORRECTED CUSTOM TAB BAR ---
class _CustomTabBar extends StatelessWidget {
  const _CustomTabBar();

  @override
  Widget build(BuildContext context) {
    // Get the TabController provided by DefaultTabController
    final TabController controller = DefaultTabController.of(context);
    final tabs = const ['Active', 'Closed'];

    // Use a ListenableBuilder to rebuild the tabs when the index changes,
    // solving the ProviderNotFoundException on TabController.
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

// --- UPDATED ACTIVE PORTFOLIO TAB (No functional change) ---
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _SummaryItem(
                  label: 'Investment',
                  value: invested,
                  color: Colors.black,
                  prefix: '₹',
                ),
                Container(
                    width: 1, height: 40, color: _primaryGreen.withOpacity(0.4)),
                _SummaryItem(
                  label: 'Live Gains',
                  value: gains,
                  color: _primaryGreen, // Match image style for green gain
                  prefix: '',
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

// --- UPDATED CLOSED PORTFOLIO TAB (No functional change) ---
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
                  prefix: '₹',
                ),
                Container(
                    width: 1, height: 40, color: _primaryGreen.withOpacity(0.4)),
                _SummaryItem(
                  label: 'Returns',
                  value: realizedGains,
                  color: realizedGains >= 0 ? _primaryGreen : const Color(0xFFE05263),
                  prefix: '',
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

// --- Summary Item (No functional change) ---
class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.value,
    required this.color,
    required this.prefix,
  });

  final String label;
  final double value;
  final Color color;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          '$prefix ${value.toStringAsFixed(1)}',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: Color(0xFF649666),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 16, color: Color(0xFF08570B
          )),
        ),
      ],
    );
  }
}

// --- Trade Card (No functional change) ---
class _TradeCard extends StatelessWidget {
  const _TradeCard({required this.trade, required this.showExit});

  final GameTrade trade;
  final bool showExit;

  @override
  Widget build(BuildContext context) {
    final bool isGain = (trade.currentValue ?? trade.stake) > trade.stake;
    final gainValue = (trade.currentValue ?? trade.stake) - trade.stake;
    final gainColor = isGain ? _primaryGreen : const Color(0xFFE05263);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _lightGreen,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(0xFF69CA6D)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (trade.status == 'Unmatched')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: _unmatchedOrange,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Color(0xFFFB7610), // border color
                  width: 1.5, // adjust as needed
                ),
              ),
              child: Text(
                'Unmatched',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFFB7610),
                ),
              ),
            ),
          if (trade.status == 'Unmatched') const SizedBox(width: 8),
            SizedBox(height: 20),
          // Top Row: Unmatched Tag, Icon, Event Name
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon (Lion head placeholder from image)
              Image.asset(
                'assets/icons/game_logo.png', // path to your icon in assets
                width: 40, // adjust size
                height: 40,
                 // optional: tint the icon like the Icon widget
              ),// Using a placeholder icon
              const SizedBox(width: 2),
              //Event Name
              Expanded(
                child: Text(
                  trade.eventName,
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500, fontSize: 13,
                  color: Color(0xFF08570B)),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),
          const Divider(height: 1, color: _cardBorderColor), // Separator line
          const SizedBox(height: 16),

          // Bottom Row: Invested, Gain, Exit Button
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // Invested & Gain Summary
              Row(
                children: [
                  const Icon(Icons.work_outline
                      ,
                      size: 20, color: Color(0xFF08570B)),
                  const SizedBox(width: 4),
                  Text(
                    'Invested ₹ ${trade.stake.toStringAsFixed(1)} ',
                    style: GoogleFonts.poppins(fontSize: 13, color: Colors.black),
                  ),
                  Text(
                    'Gain ${isGain ? '+' : '-'} ₹ ${gainValue.abs().toStringAsFixed(1)}',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: gainColor,
                    ),
                  ),
                ],
              ),

               SizedBox(width: 30),
              // Exit Button
              if (showExit)
                InkWell(
                  onTap: () {
                    // This is where your actual exit logic would go
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Exiting trade: ${trade.eventName}',
                          style: GoogleFonts.poppins(),
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _primaryGreen, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: _primaryGreen, // shadow color
                          spreadRadius: .1, // how much the shadow spreads
                          blurRadius: .2,   // blur effect
                          offset: const Offset(0, 3), // horizontal & vertical offset
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Exit',
                          style: GoogleFonts.poppins(
                            color: _primaryGreen,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 0),
                        const Icon(Icons.play_arrow_rounded,
                            size: 18, color: _primaryGreen),
                      ],
                    ),
                  ),

                ),
            ],
          ),
        ],
      ),
    );
  }
}


class _BottomNavBarPlaceholder extends StatelessWidget {
  const _BottomNavBarPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black12, width: 0.5)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _BottomNavItem(icon: Icons.home, label: 'Home', isSelected: false),
          _BottomNavItem(
              icon: Icons.shopping_cart, label: 'Cart', isSelected: false),
          _BottomNavItem(
              icon: Icons.receipt_long, label: 'Portfolio', isSelected: true),
          _BottomNavItem(icon: Icons.gamepad_rounded, label: 'Games', isSelected: false),
          _BottomNavItem(
              icon: Icons.favorite, label: 'Wishlist', isSelected: false),
        ],
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
  });

  final IconData icon;
  final String label;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? _primaryGreen : Colors.black54;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 24, color: color),
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 10, color: color),
        ),
      ],
    );
  }
}

// --- MOCK DEFINITIONS (Retained for runnability) ---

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
