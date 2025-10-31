import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prontow_flutter_app/features/profile/presentation/FAQ/faq_screen.dart';
import 'package:prontow_flutter_app/features/profile/presentation/profile_setup_screen.dart';
import 'package:prontow_flutter_app/features/profile/presentation/edit_profile_screen.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/state/app_state.dart';
import '../../auth/logic/auth_bloc.dart';
import '../../order/presentation/order_&_wishlist_screen.dart';
import '../../wallet/presentation/wallet_screen.dart';
import 'Address/address_list_screen.dart';
import 'KYC/kyc_screen.dart';
import 'Privacy&Policy/privacy_policy_screen.dart';
import 'Terms&Conditions/terms_conditions_screen.dart';

const Color _backgroundColor = Color(0xFFF5F7FA);
const Color _cardColor = Colors.white;
const LinearGradient _profileGradient = LinearGradient(
  colors: [Color(0xFF0EA74A), Color(0xFF0B5B29)],
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
);
const Color _softTileBackground = Color(0xFFE7EFFD);
const Color _tileBorder = Color(0xFFDBE6FF);
const Color _primaryText = Color(0xFF171928);
const Color _mutedText = Color(0xFF5D6173);
const Color _logoutRed = Color(0xFFFF3B30);

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch for changes in AppState, specifically userProfile and mobileNumber
    final appState = context.watch<AppState>();
    final profile = appState.userProfile;
    // Assuming mobileNumber is stored in AppState after OTP

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: _cardColor,
        elevation: 0,
        title: Text(
          'Side Menu',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: _primaryText,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: Colors.black87,
          ),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ProfileBanner(
              name: _fallback(profile['firstName']),
              email: _fallback(profile['email']),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                );
              },
            ),
            const SizedBox(height: 20),
            _QuickActionsRow(
              onWalletTap: () {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const WalletScreen()));
              },
              onSupportTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Support chat coming soon.',
                      style: GoogleFonts.poppins(),
                    ),
                  ),
                );
              },
              onPaymentsTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Payment methods management coming soon.',
                      style: GoogleFonts.poppins(),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            _MenuSection(
              items: [
                _MenuItem(
                  assetIcon: 'assets/profile/order2.png',
                  label: 'My orders',
                  onTap: (context) {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const OrderScreen()),
                    );
                  },
                ),
                _MenuItem(
                  assetIcon: 'assets/profile/location.png',
                  label: 'My Address',
                  onTap: (context) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AddressListScreen(),
                      ),
                    );
                  },
                ),
                _MenuItem(
                  assetIcon: 'assets/profile/policy.png',
                  label: 'Privacy & Policy',
                  onTap: (context) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PrivacyPolicyScreen(),
                      ),
                    );
                  },
                ),
                _MenuItem(
                  assetIcon: 'assets/profile/trems&conditions.png',
                  label: 'Terms & Conditions',
                  onTap: (context) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const TermsConditionsScreen(),
                      ),
                    );
                  },
                ),
                _MenuItem(
                  assetIcon: 'assets/profile/faq.png',
                  label: 'FAQ',
                  onTap: (context) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>ProfileFaqScreen(),
                      ),
                    );
                  },
                ),
                _MenuItem(
                  assetIcon: 'assets/profile/kyc.png',
                  label: 'KYC',
                  onTap: (context) {
                    print("KYC Clicked");
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => KycStepperScreen(onStepContinue: (value) {  },),
                      ),
                    );
                  },
                ),

              ],
            ),
            const SizedBox(height: 14),
            Center(
              child: TextButton.icon(
                onPressed: () async {
                  await context.read<AuthBloc>().logOut();
                  if (!context.mounted) return;
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                icon: const Icon(
                  Icons.power_settings_new,
                  color: _logoutRed,
                  size: 22,
                ),
                label: Text(
                  'Log out',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _primaryText.withOpacity(0.85),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _fallback(String? value, {String fallback = 'Not provided'}) {
    if (value == null || value.trim().isEmpty) {
      return fallback;
    }
    return value;
  }
}

class _ProfileBanner extends StatelessWidget {
  const _ProfileBanner({required this.name, required this.email, this.onTap});

  final String name;
  final String email;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: _profileGradient,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 2,
                ),
                image: const DecorationImage(
                  image: AssetImage('assets/profile1.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hi, $name',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(8),
              child: const Icon(
                Icons.chevron_right,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({
    required this.onWalletTap,
    required this.onSupportTap,
    required this.onPaymentsTap,
  });

  final VoidCallback onWalletTap;
  final VoidCallback onSupportTap;
  final VoidCallback onPaymentsTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _softTileBackground,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _tileBorder),
      ),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _QuickActionTile(
            iconPath: 'assets/profile/wallet.png', // 🪙 Wallet asset
            label: 'Wallet',
            onTap: onWalletTap,
          ),
          _QuickActionTile(
            iconPath: 'assets/profile/Support.png', // 💬 Support asset
            label: 'Support',
            onTap: onSupportTap,
          ),
          _QuickActionTile(
            iconPath: 'assets/profile/Payment.png', // 💳 Payments asset
            label: 'Payments',
            onTap: onPaymentsTap,
          ),
        ],
      ),
    );
  }
}


class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.iconPath,
    required this.label,
    required this.onTap,
  });

  final String iconPath;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16),

            ),
            child: Center(
              child: Image.asset(
                iconPath,
                width: 30,
                height: 30,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}


class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.items});

  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF0F0F5)),
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            _MenuTile(item: items[i]),
            if (i != items.length - 1)
              Divider(
                height: 1,
                thickness: items[i].isDividerAccent ? 2 : 1,
                color: items[i].isDividerAccent
                    ? const Color(0xFF1E64F0)
                    : const Color(0xFFE6E8F1),
              ),
          ],
        ],
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem({
    required this.assetIcon,
    required this.label,
    this.onTap,
    this.isDividerAccent = false,
  });

  final String assetIcon;
  final String label;
  final bool isDividerAccent;
  final void Function(BuildContext context)? onTap;
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.item});

  final _MenuItem item;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Image.asset(
            item.assetIcon,
            width: 25,
            height: 25,
            fit: BoxFit.contain,
            color: item.assetIcon.endsWith('.png') &&
                    item.assetIcon.contains('icons')
                ? _primaryText
                : null,
            colorBlendMode:
                item.assetIcon.contains('icons') ? BlendMode.srcIn : null,
          ),
        ),
      ),
      title: Text(
        item.label,
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: _primaryText,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: _mutedText),
      onTap: () => item.onTap?.call(context),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
    );
  }
}
