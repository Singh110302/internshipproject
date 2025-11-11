import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prontow_flutter_app/features/profile/presentation/FAQ/faq_screen.dart';
import 'package:prontow_flutter_app/features/profile/presentation/edit_profile_screen.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/state/app_state.dart';
import '../../auth/logic/auth_bloc.dart';
import '../../auth/presentation/providers/user_service.dart';
import '../../product/data/providers/product_service.dart';
import '../../address/data/providers/address_service.dart';
import '../../order/data/providers/order_service.dart';
import '../../cart/data/cart_service.dart';
import '../../wallet/data/providers/wallet_service.dart';
import '../../categories/data/providers/category_service.dart';
import '../../game/presentation/game_portfolio_screen.dart';
import '../../order/presentation/order_&_wishlist_screen.dart';
import '../../wallet/presentation/wallet_screen.dart';
import 'Address/address_list_screen.dart';
import 'KYC/kyc_screen.dart';
import 'Privacy&Policy/privacy_policy_screen.dart';
import 'Terms&Conditions/terms_conditions_screen.dart';

const Color _cardColor = Colors.white;
const LinearGradient _profileGradient = LinearGradient(
  colors: [Color(0xFF0EA74A), Color(0xFF0B5B29)],
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
);
const Color _softTileBackground = Color(0xFFE7EFFD);
const Color _tileBorder = Color(0xFFDBE6FF);
const Color _primaryText = Color(0xFF171928);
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
      backgroundColor: Colors.white,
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
            Icons.arrow_back_rounded,
            size: 18,
            color: Colors.black87,
          ),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 40, 20, 32),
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
                ).push(MaterialPageRoute(builder: (_) => const WalletScreen(sourceScreen: 'profile')));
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
            const SizedBox(height: 10),
            Divider(thickness: 1,color: Colors.grey.shade200,),
            _MenuSection(
              items: [
                _MenuItem(
                  assetIcon: 'assets/profile/order2.png',
                  label: 'My orders',
                  onTap: (context) {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const OrderScreen(sourceScreen: 'profile')),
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
                  assetIcon: 'assets/profile/wishlist.png',
                  label: 'Wishlist',
                  onTap: (context) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const WishlistScreen(),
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

                _MenuItem(
                  assetIcon: 'assets/profile/kyc.png',
                  label: 'My Portfolio',
                  onTap: (context) {
                    print("KYC Clicked");
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => GamePortfolioScreen(sourceScreen: 'profile')
                      ),
                    );
                  },
                ),

                _MenuItem(
                  assetIcon: 'assets/icons/wallet_icon.png',
                  label: 'Log out',
                  onTap: (context) async {
                    // Show confirmation dialog
                    final bool? confirmed = await showDialog<bool>(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: Text(
                            'Logout',
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                          ),
                          content: Text(
                            'Are you sure you want to logout?',
                            style: GoogleFonts.poppins(),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: Text(
                                'Cancel',
                                style: GoogleFonts.poppins(color: Colors.grey),
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: Text(
                                'Logout',
                                style: GoogleFonts.poppins(color: Colors.red),
                              ),
                            ),
                          ],
                        );
                      },
                    );

                    if (confirmed == true && context.mounted) {
                      // Clear all provider data
                      try {
                        context.read<UserService>().reset();
                        context.read<ProductService>().clear();
                        context.read<AddressService>().reset();
                        context.read<OrderService>().clear();
                        context.read<CartService>().reset();
                        context.read<WalletService>().clear();
                        context.read<CategoryService>().clear();
                      } catch (e) {
                        // Some services might not be available, continue with logout
                        print('Warning: Could not clear some services during logout: $e');
                      }
                      
                      // Perform logout
                      await context.read<AuthBloc>().logOut();
                      
                      if (!context.mounted) return;
                      
                      // Navigate to root and let BlocBuilder handle the rest
                      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
                    }
                  },
                ),

              ],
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
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: _profileGradient,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const SizedBox(width: 5),
            Container(
              width: 60,
              height: 60,

              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1,
                ),
                image: const DecorationImage(
                  image: AssetImage('assets/profile1.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 15),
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
                  const SizedBox(height: 8),
                  Text(
                    email,
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              child: const Icon(
                Icons.chevron_right,
                color: Colors.white,
                size: 30,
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
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _tileBorder),
      ),
      padding: const EdgeInsets.fromLTRB(0, 20, 10, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Each tile takes up equal width and centers itself
          Expanded(
            child: _QuickActionTile(
              iconPath: 'assets/profile/wallet.png',
              label: 'Wallet',
              onTap: onWalletTap,
            ),
          ),
          Expanded(
            child: _QuickActionTile(
              iconPath: 'assets/profile/Support.png',
              label: 'Support',
              onTap: onSupportTap,
            ),
          ),
          Expanded(
            child: _QuickActionTile(
              iconPath: 'assets/icons/thistory.png',
              label: 'Transaction\nHistory',
              onTap: onPaymentsTap,
            ),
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
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            iconPath,
            width: 25,
            height: 25,
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12,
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
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            _MenuTile(item: items[i]),
            if (i != items.length - 1) ...[
              // Add extra spacing before logout item
              if (items[i + 1].label == 'Log out') 
                const SizedBox(height: 8),
              Divider(
                height: 1,
                thickness: items[i].isDividerAccent ? 2 : 
                          (items[i + 1].label == 'Log out' ? 2 : 1),
                color: items[i].isDividerAccent
                    ? const Color(0xFF1E64F0)
                    : (items[i + 1].label == 'Log out' 
                        ? Colors.grey.shade300 
                        : const Color(0xFFE6E8F1)),
              ),
              if (items[i + 1].label == 'Log out') 
                const SizedBox(height: 8),
            ],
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
    final isLogout = item.label == 'Log out';
    
    return ListTile(
      leading: Container(
        height:20,
        width: 30,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: isLogout
              ? Icon(
                  Icons.power_settings_new,
                  size: 20,
                  color: _logoutRed,
                )
              : Image.asset(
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
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: isLogout ? _logoutRed : _primaryText,
        ),
      ),
      onTap: () => item.onTap?.call(context),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
    );
  }
}
