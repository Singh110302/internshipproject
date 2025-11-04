import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prontow_flutter_app/features/wallet/presentation/WithdrawHistory/withdraw_history.dart';
import 'package:provider/provider.dart';
import '../../../../core/state/app_state.dart';
import '../gamezone/game_dashboard_screen.dart';
import 'game_play_history_screen.dart';
import 'game_tds_dashboard_screen.dart';
import '../../../wallet/presentation/TransactionHistory/transactions_history_screen.dart';

const Color _pageBackground = Color(0xFFF8FBF6);
const Color _primaryGreen = Color(0xFF08570B);
const Color _cardPale = Color(0xFFE9FDE9);

class GameWalletScreen extends StatefulWidget {
  const GameWalletScreen({super.key});

  @override
  State<GameWalletScreen> createState() => _GameWalletScreenState();
}

class _GameWalletScreenState extends State<GameWalletScreen> {
  bool _showBreakdown = true;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final totalBalance = appState.gameBalance;
    final depositBalance = appState.gameWalletDepositBalance;
    final winningsBalance = appState.gameWalletWinningsBalance;
    final promotionalBalance = appState.gameWalletPromotionalBalance;

    return Scaffold(
      backgroundColor: _pageBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 28),
              _buildTotalBalance(totalBalance),
              const SizedBox(height: 22),
              _buildDepositSection(
                context,
                depositBalance,
                winningsBalance,
                promotionalBalance,
              ),
              const SizedBox(height: 26),
              _buildQuickLinkTile(
                context: context,
                label: 'Playing History',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const GamePlayHistoryScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildQuickLinkTile(
                context: context,
                label: 'Transaction History',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const TransactionsHistoryScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildQuickLinkTile(
                context: context,
                label: 'Withdrawal History',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const WithdrawalHistoryScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildQuickLinkTile(
                context: context,
                label: 'TDS Dashboard',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const GameTdsDashboardScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  ///App Bar
  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        _RoundIconButton(
          icon: Icons.arrow_back_rounded,
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => GameDashboardScreen()),
            );
          },
        ),
        const SizedBox(width: 16),
        Text(
          'Account',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF09580C),
          ),
        ),
      ],
    );
  }

  ///Total Balance
  Widget _buildTotalBalance(double amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '₹ ${amount.toStringAsFixed(2)}',
          style: GoogleFonts.poppins(
            fontSize: 30,
            fontWeight: FontWeight.w600,
            color: Color(0xFF08570B),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Total Balance',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF08570B),
          ),
        ),
      ],
    );
  }

  ///DepositSection
  Widget _buildDepositSection(
    BuildContext context,
    double depositBalance,
    double winningsBalance,
    double promotionalBalance,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE9FDE9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD7E4D9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            decoration: BoxDecoration(
              color: const Color(0xFFCFFFD1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  height: 35,
                  width: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6EE084), Color(0xFF4BBF6B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Deposit Amount',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF08570B),
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        '₹ ${depositBalance.toStringAsFixed(2)}',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF006400),
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const TransactionsHistoryScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4BBF6B),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          12,
                        ), // 👈 keeps button shape same as border
                      ),
                    ),
                    child: Text(
                      'Add Cash',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => setState(() => _showBreakdown = !_showBreakdown),
            child: Container(
              height: 40,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF649666),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _showBreakdown ? 'Hide Breakdown' : 'Show Breakdown',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Icon(
                      size: 25,
                      _showBreakdown
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            crossFadeState: _showBreakdown
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
            firstChild: const SizedBox.shrink(),
            secondChild: Column(
              children: [
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  child: Column(
                    children: [
                      _BreakdownRow(
                        iconWidget: Image.asset(
                          'assets/icons/games/winnings.png', // 🏆 replace with your asset path
                          height: 50,
                          width: 50,
                        ),
                        title: 'Winnings',
                        amount: winningsBalance,
                        trailing: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: OutlinedButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Verification flow coming soon.',
                                    ),
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: const Color(0xFFE9FDE9),
                                side: const BorderSide(
                                  color: Color(0xFF69CA6D),
                                  width: 2,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                'Verify Now',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _primaryGreen,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: Color(0xFF69CA6D)),
                      const SizedBox(height: 16),
                      _BreakdownRow(
                        iconWidget: Image.asset(
                          'assets/icons/games/gift.png', // 🎁 replace with your asset path
                          height: 50,
                          width: 50,
                        ),
                        title: 'Promotional',
                        amount: promotionalBalance,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ///Tiles for other screen
  Widget _buildQuickLinkTile({
    required BuildContext context,
    required String label,
    VoidCallback? onTap,
  }) {
    return Material(
      color: _cardPale,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap:
            onTap ??
            () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('$label coming soon.')));
            },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.grey.shade300, // light grey border
              width: 1.2,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF08570B),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: _primaryGreen,
                size: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

///Back Button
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

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    this.icon,
    this.iconWidget,
    required this.title,
    required this.amount,
    this.trailing,
  });

  final IconData? icon;
  final Widget? iconWidget;
  final String title;
  final double amount;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final Widget leading = Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFE6F6E4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child:
            iconWidget ??
            Icon(
              icon ?? Icons.account_balance_wallet_outlined,
              color: _primaryGreen,
              size: 24,
            ),
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        leading,
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF649666),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '₹ ${amount.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: _primaryGreen,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
