import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prontow_flutter_app/features/game/presentation/more_options.dart';
import 'package:provider/provider.dart';
import 'package:prontow_flutter_app/features/game/presentation/providers/game_provider.dart';
import '../../../core/state/app_state.dart';
import '../../common/widgets/primary_bottom_nav.dart';
import '../../dashboard/presentation/home_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../widgets/game_dashboard_bottom_nav.dart';
import 'game_event_screen.dart';
import 'game_event_trade_screen.dart';
import 'game_leaderboard_screen.dart';
import 'game_portfolio_screen.dart' hide GameDirection;
import 'game_wallet_screen.dart';

const Color _dashboardGreen = Color(0xFF0B5B29);
const Color _dashboardBackground = Color(0xFFF5F8F2);
const Color _tileBorder = Color(0xFFDBE6FF);

class GameDashboardScreen extends StatefulWidget {
  const GameDashboardScreen({super.key});

  @override
  State<GameDashboardScreen> createState() => _GameDashboardScreenState();
}

class _GameDashboardScreenState extends State<GameDashboardScreen> {
  bool _liveToggle = false;
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    // Defer fetch to after first frame so context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final provider = context.read<GameProvider>();
        provider.fetchEvents();
      } catch (_) {
        // provider might not be available in some test contexts
      }
    });
  }

  @override
  Widget build(BuildContext context) {
  final appState = context.watch<AppState>();
  final gameProvider = context.watch<GameProvider>();
  // Prefer events from GameProvider (fetched from API). Fall back to AppState if empty.
  final events = gameProvider.events.isNotEmpty ? gameProvider.events : appState.gameEvents;
    final balance = appState.gameBalance;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: _GameDashboardAppBar(balance: balance),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future<void>.delayed(const Duration(milliseconds: 400));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _HeroBanner(),
              /**    _QuickLauncherRow(
                onHistoryTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const GamePlayHistoryScreen(),
                    ),
                  );
                },
                onTransactionsTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const GameTransactionsScreen(),
                    ),
                  );
                },
                onTdsTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const GameTdsDashboardScreen(),
                    ),
                  );
                },
                onLeaderboardTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const GameLeaderboardScreen(),
                    ),
                  );
                },
              ), **/
              const SizedBox(height: 10),
              _SectionHeader(
                title: 'Trending',
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'LIVE',
                      style: GoogleFonts.poppins(
                        color: Color(0xFF09580C),
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Transform.scale(
                      scale: 0.8,
                      child: Switch(
                        value: _liveToggle,
                        activeColor: _dashboardGreen,
                        activeTrackColor: _dashboardGreen.withOpacity(0.5),
                        inactiveThumbColor: Colors.white,
                        inactiveTrackColor: Colors.grey.shade300,
                        trackOutlineColor:
                            WidgetStateProperty.resolveWith<Color?>(
                              (states) => Colors.transparent,
                            ),
                        onChanged: (value) =>
                            setState(() => _liveToggle = value),
                      ),
                    ),

                    Container(
                      height: 22,
                      width: 1,
                      color: Color(0xFF09580C), // subtle grey line
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8,
                      ), // spacing around divider
                    ),

                    TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'See all markets coming soon.',
                              style: GoogleFonts.poppins(),
                            ),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min, // keeps the row compact
                        children: [
                          Text(
                            'See All',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              color: _dashboardGreen,
                            ),
                          ),
                          const SizedBox(
                            width: 6,
                          ), // small spacing between text and icon
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 14, // smaller icon to match text size
                            color: _dashboardGreen,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _CategoryChips(
                events: events,
                selectedId: _selectedCategoryId,
                onSelected: (id) => setState(() => _selectedCategoryId = id),
              ),
              const SizedBox(height: 35),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      'Trending Markets',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF09580C),
                      ),
                    ),
                  )///Filter Button
                  /*
                  TextButton.icon(
                    onPressed: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const GameFilterScreen(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.tune_rounded,
                      color: _dashboardGreen,
                    ),
                    label: Text(
                      'Filter',
                      style: GoogleFonts.poppins(
                        color: _dashboardGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                   */
                ],
              ),
              const SizedBox(height: 35),
              Column(
                children: events
                    .where(
                      (event) => _selectedCategoryId == null
                          ? true
                          : event.id == _selectedCategoryId,
                    )
                    .map(
                      (event) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _GameEventCard(event: event),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: GameDashboardBottomNav(
        currentIndex: 2, // 0: Home, 1: Portfolio, 2: Game, 3: Wallet, 4: More
        onTap: (int index) {
          if (index == 0) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => HomeScreen()),
              (route) => false,
            );
          } else if (index == 1) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => GamePortfolioScreen()),
                  (route) => false,
            );
          } else if (index == 2) {
            // Already on Game
          } else if (index == 3) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => GameWalletScreen()),
              (route) => false,
            );
          } else if (index == 4) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => MoreOptionScreen()),
                  (route) => false,
            );
          }
        },
      ),

    );
  }
}

class _GameDashboardAppBar extends StatelessWidget {
  const _GameDashboardAppBar({required this.balance});

  final double balance;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 70,
      backgroundColor: Colors.white,
      automaticallyImplyLeading: false,
      titleSpacing: 2,
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _AvatarButton(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
            ),
             Row(
              children: [
                // Game currency icon and count
                _WalletBadge(
                  icon: 'assets/g_logo.png', // replace with your asset
                  count: 500,
                ),
                const SizedBox(width: 16),
                _WalletBadge(
                  icon: 'assets/g_logo.png', // replace with your asset
                  count: 218,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _formatBalance(double balance) {
  if (balance >= 100000) {
    // Convert to lakhs (1L = 100000)
    double inLakhs = balance / 100000;
    return '₹ ${inLakhs.toStringAsFixed(inLakhs % 1 == 0 ? 0 : 1)}L';
  } else if (balance >= 1000) {
    // Optionally show in thousands
    double inThousands = balance / 1000;
    return '₹ ${inThousands.toStringAsFixed(inThousands % 1 == 0 ? 0 : 1)}K';
  } else {
    // Normal amount
    return '₹ ${balance.toStringAsFixed(1)}';
  }
}

class _AvatarButton extends StatelessWidget {
  const _AvatarButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: Colors.white,
            child: ClipOval(
              child: Image.asset(
                'assets/profile1.png',
                width: 40,
                height: 40,
                fit: BoxFit.cover,
              ),
            ),
          ),
          /* Positioned(
            bottom: -8,
            right: -8,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black, width: 1.4),
              ),
              child: const Icon(
                Icons.list_alt_outlined,
                size: 18,
                color: Colors.black,
              ),
            ),
          ),

          */
        ],
      ),
    );
  }
}

///Balance card
class _BalanceChip extends StatelessWidget {
  const _BalanceChip({required this.balance, required this.onAddCash});

  final double balance;
  final VoidCallback onAddCash;

  @override
  Widget build(BuildContext context) {
    return Stack(
      // <--- Wrap with Stack to allow positioning
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 28,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(20.0),
              bottomRight: Radius.circular(20.0),
              topLeft: Radius.circular(0.0),
              bottomLeft: Radius.circular(0.0),
            ),

            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0x0020A457), Color(0xFF20A457), Color(0xFF0B5B29)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0B5B29).withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.only(left: 16, top: 0, bottom: 0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: onAddCash,
                child: Text(
                  _formatBalance(balance),
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const GameWalletScreen()),
                  );
                },
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF45D57B), Color(0xFF0B5B29)],
                    ),
                  ),

                  child: Center(
                    child: Image.asset(
                      'assets/icons/games/games_wallet.png',
                      width: 18,
                      height: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

///Appbar Icons
class _IconCircleButton extends StatelessWidget {
  const _IconCircleButton({required this.onTap, this.assetPath});

  final String? assetPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: assetPath != null
            ? Image.asset(
                assetPath!,
                width: 30,
                height: 30,
                fit: BoxFit.contain,
              )
            : const Icon(Icons.help_outline, size: 30, color: Colors.black54),
      ),
    );
  }
}

/// Match Banner
class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Image.asset(
          'assets/match_banner1.png',
          height: 100,
          width: 380,
          fit: BoxFit.fitWidth,
        ),
      ),
    );
  }
}

class _QuickLauncherRow extends StatelessWidget {
  const _QuickLauncherRow({
    required this.onHistoryTap,
    required this.onTransactionsTap,
    required this.onTdsTap,
    required this.onLeaderboardTap,
  });

  final VoidCallback onHistoryTap;
  final VoidCallback onTransactionsTap;
  final VoidCallback onTdsTap;
  final VoidCallback onLeaderboardTap;

  @override
  Widget build(BuildContext context) {
    final buttons = [
      _LauncherButton(
        icon: Icons.history_rounded,
        label: 'History',
        onTap: onHistoryTap,
      ),
      _LauncherButton(
        icon: Icons.receipt_long_outlined,
        label: 'Transactions',
        onTap: onTransactionsTap,
      ),
      _LauncherButton(
        icon: Icons.account_balance_wallet_outlined,
        label: 'TDS',
        onTap: onTdsTap,
      ),
      _LauncherButton(
        icon: Icons.emoji_events_outlined,
        label: 'Leaderboard',
        onTap: onLeaderboardTap,
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: buttons
            .map(
              (button) => Padding(
                padding: const EdgeInsets.only(right: 12),
                child: button,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _LauncherButton extends StatelessWidget {
  const _LauncherButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 110,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _tileBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: _dashboardGreen),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF09580C),
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({
    required this.events,
    required this.selectedId,
    required this.onSelected,
  });

  final List<GameEvent> events;
  final String? selectedId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 75,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: events.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final event = events[index];
          final selected = event.id == selectedId;
          final iconAsset = event.icon ?? 'assets/icons/diamonds.png';

          return GestureDetector(
            onTap: () => onSelected(selected ? null : event.id),
            child: Material(
              elevation: selected ? 6 : 2, // Material elevation
              shadowColor: Colors.black.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                margin: EdgeInsets.symmetric(vertical: 8),
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFFDFFFE8)
                      : const Color(0xFFF4FFF5),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected
                        ? const Color(0xFF1B5E20)
                        : Colors.transparent,
                    width: selected ? 1.5 : 0.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey,
                      blurRadius: 4,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      event.match,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: const Color(0xFF08570B),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(6),
                      child: Image.asset(
                        iconAsset,
                        height: 18,
                        width: 18,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GameEventCard extends StatelessWidget {
  const _GameEventCard({required this.event});

  final GameEvent event;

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
                top: Radius.circular(24),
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
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => GameEventScreen(eventId: event.id),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFE9FDE9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _tileBorder),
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
                          Image.asset('assets/g_logo.png', width: 15, height: 15),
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
                      color: const  Color(0xFFCB3157),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('No ', style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          )),
                          Image.asset('assets/g_logo.png', width: 15, height: 15,),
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
                      Image.asset('assets/g_logo.png', width: 13, height: 13),
                      const SizedBox(width: 2),
                      Text(
                        '${event.priceYes.toStringAsFixed(1)} → ',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF09580C),
                        ),
                      ),
                      Image.asset('assets/g_logo.png', width: 13, height: 13),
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
                      Image.asset('assets/g_logo.png', width: 13, height: 13),
                      const SizedBox(width: 2),
                      Text(
                        '${event.priceNo.toStringAsFixed(1)} → ',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF09580C),
                        ),
                      ),
                      Image.asset('assets/g_logo.png', width: 13, height: 13),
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


class _WalletBadge extends StatelessWidget {
  final String icon;
  final int count;
  const _WalletBadge({required this.icon, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(icon, width: 24, height: 24),
        const SizedBox(width: 2),
        Text(
          count.toString(),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF2AA85D),
            fontSize: 18,
          ),
        )
      ],
    );
  }
}

