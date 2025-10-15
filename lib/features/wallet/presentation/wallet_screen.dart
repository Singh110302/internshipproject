import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart';
import 'add_money_screen.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key, this.onClose});

  final VoidCallback? onClose;

  static const Color _primaryGreen = Color(0xFF1A5A0A);
  static const Color _lightGrey = Color(0xFFF6F7FB);
  static const Color _borderGrey = Color(0xFFE5E7EB);
  static const Color _mutedText = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final walletBalance = appState.walletBalance;
    final shoppingCredits = walletBalance.round();
    final transactions = appState.walletTransactions;
    final freeGameTokens =
        appState.gameWalletPromotionalBalance.round().clamp(0, 999999);
    final winningGameTokens =
        appState.gameWalletWinningsBalance.round().clamp(0, 999999);
    final cashWinnings = appState.gameWalletDepositBalance;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(12.0),
          child: _RoundIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onPressed: () {
              final navigator = Navigator.of(context);
              if (navigator.canPop()) {
                navigator.pop();
              } else if (onClose != null) {
                onClose!();
              } else {
                navigator.maybePop();
              }
            },
          ),
        ),
        title: Text(
          'Wallet',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ShoppingCreditsCard(
              credits: shoppingCredits,
              onTopUp: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AddMoneyScreen()),
                );
              },
            ),
            const SizedBox(height: 32),
            Text(
              'Game Tokens',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            _GameTokenTile(
              title: 'Free Game tokens',
              value: freeGameTokens.toString(),
              asset: 'assets/g_logo.png',
              actionLabel: 'Earn More',
              onAction: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Earning free tokens coming soon.',
                      style: GoogleFonts.poppins(),
                    ),
                  ),
                );
              },
            ),
            const Divider(
              height: 28,
              color: Colors.grey,
              thickness: 1,
            ),
            _GameTokenTile(
              title: 'Winning Game tokens',
              value: winningGameTokens.toString(),
              asset: 'assets/g_logo.png',
              actionLabel: 'Earn More',
              onAction: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Earn more winning tokens coming soon.',
                      style: GoogleFonts.poppins(),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            Text(
              'Cash Winnings',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            _CashWinningsTile(
              amount: cashWinnings,
              onTransfer: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Transfer feature coming soon.',
                      style: GoogleFonts.poppins(),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 30),
            _LinkTile(
              label: 'Transactions History',
              assetIcon: 'assets/trns.png',
              isLink: true,
              onTap: () {
                // Could navigate to transaction history screen.
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Transactions history is under development.',
                      style: GoogleFonts.poppins(),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            _LinkTile(
              label: 'Customer Support',
              assetIcon: 'assets/profile/Support.png',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Support chat coming soon.',
                      style: GoogleFonts.poppins(),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ShoppingCreditsCard extends StatelessWidget {
  const _ShoppingCreditsCard({
    required this.credits,
    required this.onTopUp,
  });

  final int credits;
  final VoidCallback onTopUp;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      shadowColor: Colors.black, // smooth shadow
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: WalletScreen._borderGrey),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: WalletScreen._lightGrey,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Image.asset(
                      'assets/icons/prontow_coin.png',
                      width: 42,
                      height: 42,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(width: 18),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Shopping credits',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      credits.toString(),
                      style: GoogleFonts.poppins(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: WalletScreen._primaryGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onTopUp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: WalletScreen._primaryGreen,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  'Top Up',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameTokenTile extends StatelessWidget {
  const _GameTokenTile({
    required this.title,
    required this.value,
    required this.asset,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String value;
  final String asset;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: WalletScreen._lightGrey,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Image.asset(
                asset,
                width: 40,
                height: 40,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFFEBD7FF),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: Text(
              actionLabel,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF6A1B9A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CashWinningsTile extends StatelessWidget {
  const _CashWinningsTile({required this.amount, required this.onTransfer});

  final double amount;
  final VoidCallback onTransfer;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Image.asset(
              'assets/money.png',
              width: 30,
              height: 30,
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '₹ ${amount.toStringAsFixed(0)}',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),

            ],
          ),
        ),
        TextButton(
          onPressed: onTransfer,
          style: TextButton.styleFrom(
            backgroundColor: const Color(0xFF72DE66),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          ),
          child: Text(
            'Transfer',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ),
      ],
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.label,
    this.leadingIcon,
    this.assetIcon,
    this.isLink = false,
    required this.onTap,
  });

  final String label;
  final IconData? leadingIcon;
  final String? assetIcon;
  final bool isLink;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            if (assetIcon != null)
              Image.asset(
                assetIcon!,
                width: 26,
                height: 26,
                fit: BoxFit.contain,
              )
            else if (leadingIcon != null)
              Icon(
                leadingIcon,
                size: 24,
                color: Colors.black87,
              ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isLink ? const Color(0xFF0B63E3) : Colors.black87,
                  decoration:
                      isLink ? TextDecoration.underline : TextDecoration.none,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Colors.black87,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletTransactionTile extends StatelessWidget {
  const _WalletTransactionTile({required this.transaction});

  final WalletTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final amountColor = Colors.black;
    final amountPrefix = transaction.isCredit ? '+' : '-';
    final descriptor = transaction.isCredit ? 'Deposit' : 'Payment';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: WalletScreen._borderGrey),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  transaction.title,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
              Text(
                '${amountPrefix}₹${transaction.amount.toStringAsFixed(0)}',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                  color: amountColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDateTime(transaction.date),
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                descriptor,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: WalletScreen._mutedText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _formatDateTime(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final eventDay = DateTime(date.year, date.month, date.day);
    final isToday = today == eventDay;
    final isYesterday = today.subtract(const Duration(days: 1)) == eventDay;
    final monthNames = const [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final buffer = StringBuffer();
    if (isToday) {
      buffer.write('Today');
    } else if (isYesterday) {
      buffer.write('Yesterday');
    } else {
      buffer.write('${monthNames[date.month - 1]} ${date.day}');
    }

    buffer.write(' ${_formatTime(date)}');
    return buffer.toString().trim();
  }

  static String _formatTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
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
