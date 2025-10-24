import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart';
import 'add_money_screen.dart';
import 'loss_protection_info_screen.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key, this.onClose});

  final VoidCallback? onClose;

  static const Color _primaryGreen = Color(0xFF1A5A0A);
  static const Color _shoppingAccent = Color(0xFF8D9713);
  static const Color _warningRed = Color(0xFFD63247);
  static const Color _tokenCardBg = Color(0xFFF9E6F5);
  static const Color _tokenButtonBg = Color(0xFFE8D6FF);
  static const Color _tokenButtonText = Color(0xFF7C4DFF);
  static const Color _cashCardBg = Color(0xFFE6F9E1);
  static const Color _cashButtonBg = Color(0xFF4CD964);
  static const Color _cashButtonText = Color(0xFF114421);
  static const Color _quickLinkIconBg = Color(0xFFF2F4F8);
  static const Color _mutedText = Color(0xFF6B7280);
  static const Color _borderGrey = Color(0xFFE5E7EB);

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final walletBalance = appState.walletBalance;
    final shoppingCredits = walletBalance.round();
    final transactions = appState.walletTransactions;
    final freeGameTokens = appState.gameWalletPromotionalBalance.round().clamp(
      0,
      999999,
    );
    final winningGameTokens = appState.gameWalletWinningsBalance.round().clamp(
      0,
      999999,
    );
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
            Text(
              'Shopping Credits',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _shoppingAccent,
              ),
            ),
            const SizedBox(height: 12),
            _ShoppingCreditsCard(
              credits: shoppingCredits,
              onTopUp: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AddMoneyScreen()),
                );
              },
            ),
            const SizedBox(height: 12),
            const _LossProtectionBanner(),
            const SizedBox(height: 28),
            Text(
              'Game tokens',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF6E3FFD),
              ),
            ),
            const SizedBox(height: 14),
            _GameTokensCard(
              freeTokens: freeGameTokens,
              winningTokens: winningGameTokens,
              onFreeAction: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Earning free tokens coming soon.',
                      style: GoogleFonts.poppins(),
                    ),
                  ),
                );
              },
              onWinningAction: () {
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
            const SizedBox(height: 26),
            Text(
              'Cash Winnings',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF8A3FFC),
              ),
            ),
            const SizedBox(height: 14),
            _CashWinningsCard(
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
            const SizedBox(height: 28),
            _QuickLinkList(
              links: [
                _QuickLinkData(
                  label: 'Transactions History',
                  assetIcon: 'assets/icons/wallet_trans.png',
                  onTap: () {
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
                _QuickLinkData(
                  label: 'Customer Support',
                  assetIcon: 'assets/icons/wallet_support.png',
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
                _QuickLinkData(
                  label: 'Withdrawal History',
                  assetIcon: 'assets/icons/wallet_withdraw.png',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Withdrawal history coming soon.',
                          style: GoogleFonts.poppins(),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ShoppingCreditsCard extends StatelessWidget {
  const _ShoppingCreditsCard({required this.credits, required this.onTopUp});

  final int credits;
  final VoidCallback onTopUp;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: 28),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset(
                    'assets/icons/prontow_coin.png',
                    height: 40,
                    width: 40,
                  ),
                  const SizedBox(width: 16),
                  Text(
                    credits.toString(),
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: WalletScreen._primaryGreen,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        ElevatedButton(
          onPressed: onTopUp,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF8C94C),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
          ),
          child: Text(
            'Top Up',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF3D2E00),
            ),
          ),
        ),
      ],
    );
  }
}

class _LossProtectionBanner extends StatelessWidget {
  const _LossProtectionBanner();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(
          'assets/icons/wallet_info.png',
          color: WalletScreen._warningRed,
          height: 20,
          width: 20,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const LossProtectionInfoScreen(),
                ),
              );
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    'No money loss protection applied',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: WalletScreen._warningRed,
                      decoration: TextDecoration.underline,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                Image.asset(
                  'assets/icons/wallet_like.png',
                  color: WalletScreen._warningRed,
                  height: 16,
                  width: 16,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GameTokensCard extends StatelessWidget {
  const _GameTokensCard({
    required this.freeTokens,
    required this.winningTokens,
    required this.onFreeAction,
    required this.onWinningAction,
  });

  final int freeTokens;
  final int winningTokens;
  final VoidCallback onFreeAction;
  final VoidCallback onWinningAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
      decoration: BoxDecoration(
        color: WalletScreen._tokenCardBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          _TokenRow(
            title: 'Free game tokens',
            value: freeTokens.toString(),
            asset: 'assets/g_logo.png',
            onAction: onFreeAction,
          ),
          const SizedBox(height: 14),
          Container(
            height: 1,
            color: Colors.black.withOpacity(0.08),
          ),
          const SizedBox(height: 14),
          _TokenRow(
            title: 'Winning Game tokens',
            value: winningTokens.toString(),
            asset: 'assets/g_logo.png',
            onAction: onWinningAction,
          ),
        ],
      ),
    );
  }
}

class _TokenRow extends StatelessWidget {
  const _TokenRow({
    required this.title,
    required this.value,
    required this.asset,
    required this.onAction,
  });

  final String title;
  final String value;
  final String asset;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: Image.asset(
              asset,
              width: 32,
              height: 32,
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
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            backgroundColor: WalletScreen._tokenButtonBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: Color(0xFFB282CC), width: .8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          ),
          child: Text(
            'Earn More',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: WalletScreen._tokenButtonText,
            ),
          ),
        ),
      ],
    );
  }
}

class _CashWinningsCard extends StatelessWidget {
  const _CashWinningsCard({required this.amount, required this.onTransfer});

  final double amount;
  final VoidCallback onTransfer;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: WalletScreen._cashCardBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
            child: Center(
              child: Image.asset('assets/money.png', width: 50, height: 50),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Row(
              children: [
                const SizedBox(width: 6),
                Text(
                  amount.toStringAsFixed(0),
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onTransfer,
            style: TextButton.styleFrom(
              backgroundColor: WalletScreen._cashButtonBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Colors.black, width: .8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            ),
            child: Text(
              'Transfer',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: WalletScreen._cashButtonText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickLinkData {
  const _QuickLinkData({
    required this.label,
    required this.assetIcon,
    required this.onTap,
  });

  final String label;
  final String assetIcon;
  final VoidCallback onTap;
}

class _QuickLinkList extends StatelessWidget {
  const _QuickLinkList({required this.links});

  final List<_QuickLinkData> links;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < links.length; i++) ...[
          _QuickLinkTile(data: links[i]),
          if (i != links.length - 1) const SizedBox(height: 16),
        ],
      ],
    );
  }
}

class _QuickLinkTile extends StatelessWidget {
  const _QuickLinkTile({required this.data});

  final _QuickLinkData data;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: data.onTap,
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: WalletScreen._quickLinkIconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
            child: Image.asset(
              data.assetIcon,
              width: 40,
              height: 40,
              fit: BoxFit.contain,
            ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                data.label,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, size: 24, color: Colors.black),
          ],
        ),
      ),
    );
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
