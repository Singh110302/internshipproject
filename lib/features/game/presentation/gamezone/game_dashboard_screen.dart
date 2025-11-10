import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prontow_flutter_app/features/game/presentation/event/game_details.dart';
import 'package:prontow_flutter_app/features/game/presentation/more/more_options.dart';
import 'package:provider/provider.dart';
import '../../../wallet/presentation/wallet_screen.dart';
import '../providers/game_provider.dart';
import '../../../../core/models/game_event.dart';
import '../../../../core/state/app_state.dart';
import '../../../dashboard/presentation/home_screen.dart';
import '../../../profile/presentation/profile_screen.dart';
import '../../widgets/game_dashboard_bottom_nav.dart';
import '../event/game_event_trade_screen.dart';
import '../game_portfolio_screen.dart' hide GameDirection;

const Color _dashboardGreen = Color(0xFF0B5B29);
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final provider = context.read<GameProvider>();
        provider.fetchEvents();
      } catch (_) {
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final gameProvider = context.watch<GameProvider>();
    final events = gameProvider.events.isNotEmpty ? appState.gameEvents : appState.gameEvents;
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
          padding: const EdgeInsets.fromLTRB(20, 0, 17, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _HeroBanner(),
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
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    Transform.scale(
                      scale: 0.7,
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
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'See All',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              color: _dashboardGreen,
                            ),
                          ), // small spacing between text and icon
                          Icon(
                            Icons.arrow_right,
                            size: 22, // smaller icon to match text size
                            color: _dashboardGreen,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              _CategoryChips(
                events: events,
                selectedId: _selectedCategoryId,
                onSelected: (id) => setState(() => _selectedCategoryId = id),
              ),

              const SizedBox(height: 5),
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
                  )
                ],
              ),
              const SizedBox(height: 10),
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
              MaterialPageRoute(builder: (context) => WalletScreen(sourceScreen: 'game')),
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
      toolbarHeight: 80,
      backgroundColor: Colors.white,
      automaticallyImplyLeading: false,
      titleSpacing: 2,
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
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
                  icon: 'assets/g_logo1.png', // replace with your asset
                  count: 500,
                ),
                _WalletBadge(
                  icon: 'assets/g_logo2.png', // replace with your asset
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

/// Match Banner
class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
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
              fontSize: 15,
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
    // Split events into two rows
    final firstRowEvents = <GameEvent>[];
    final secondRowEvents = <GameEvent>[];
    
    for (int i = 0; i < events.length; i++) {
      if (i % 2 == 0) {
        firstRowEvents.add(events[i]);
      } else {
        secondRowEvents.add(events[i]);
      }
    }

    return SizedBox(
      width: double.infinity,
      height: 130, // Increased height for two rows
      child: Column(
        children: [
          // First Row - Horizontally Scrollable
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 0),
              itemCount: firstRowEvents.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final event = firstRowEvents[index];
                return _buildCategoryChip(context, event, event.id == selectedId);
              },
            ),
          ),
          // Second Row - Horizontally Scrollable
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 0),
              itemCount: secondRowEvents.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final event = secondRowEvents[index];
                return _buildCategoryChip(context, event, event.id == selectedId);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(BuildContext context, GameEvent event, bool selected) {
    final iconAsset = event.icon ?? 'assets/icons/game_logo.png';
    
    return GestureDetector(
      onTap: () => onSelected(selected ? null : event.id),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            margin: const EdgeInsets.symmetric(vertical: 3),
            duration: const Duration(milliseconds: 180),
            width: 150,
            height: 70,// Fixed width for consistent card size
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4,),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: selected 
                  ? [const Color(0xFFDFFFE8), const Color(0xFFE8F5E8)]
                  : [const Color(0xFFF0FDF4), const Color(0xFFF4FFF5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected
                    ? const Color(0xFF1B5E20)
                    : const Color(0xFFE5E7EB),
                width: selected ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    event.match,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: const Color(0xFF08570B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: EdgeInsets.fromLTRB(0, 5, 0, 0),
                  child: Image.asset(
                    iconAsset,
                    height: 30,
                    width: 30,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.sports_cricket,
                      size: 20,
                      color: Color(0xFF08570B),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // LIVE badge positioned at the top of the chip
          if (selected)
            Positioned(
              top: -5,
              right: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF3B30),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  'LIVE',
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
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
              builder: (_) => GameDetailsScreen(gameEvent: event),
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
                            '${event.traders} Trades',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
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
                      color: const  Color(0xFFCB3157),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('No ', style: GoogleFonts.poppins(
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

class _WalletBadge extends StatelessWidget {
  final String icon;
  final int count;
  const _WalletBadge({required this.icon, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(icon, width: 40, height: 40),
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
