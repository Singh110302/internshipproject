import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:prontow_flutter_app/features/wallet/presentation/AddMoney/add_money_screen.dart';
import '../../data/referral_service.dart';
import '../widgets/referral_dialog.dart';

const Color _lightGreyBackground = Color(0xFFF0F0F0); // Background color of the whole screen

const Color _lightGreenCard = Color(0xFFE8F5E9); // Light green for the cards
const Color _darkGreenText = Color(0xFF1A5A0A); // Very dark green for emphasis
const Color _darkerGreyText = Color(0xFF424242); // Darker grey for main body text
const Color _yellowishOrange = Color(0xFFFFCC80); // For "Top up Now" button
const Color _deepOrangeText = Color(0xFFE65100); // For "Top up Now" text

class EarnFreeTokens2Screen extends StatefulWidget {
  const EarnFreeTokens2Screen({super.key});

  @override
  State<EarnFreeTokens2Screen> createState() => _EarnFreeTokens2ScreenState();
}

class _EarnFreeTokens2ScreenState extends State<EarnFreeTokens2Screen> {
  late ReferralService referralService;

  @override
  void initState() {
    super.initState();
    referralService = ReferralService();
    _initializeReferralService();
  }

  Future<void> _initializeReferralService() async {
    try {
      await referralService.initialize();
    } catch (e) {
      debugPrint('Failed to initialize referral service: $e');
    }
  }

  Future<void> _handleReferNow(BuildContext context) async {
    try {
      // Ensure referral service is initialized
      if (referralService.userReferralCode == null) {
        await referralService.initialize();
      }

      // Show referral dialog
      if (context.mounted) {
        await showDialog(
          context: context,
          builder: (context) => ChangeNotifierProvider.value(
            value: referralService,
            child: ReferralDialog(referralService: referralService),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to show referral options: ${e.toString()}',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _lightGreyBackground, // Overall screen background color
      appBar: AppBar(
        backgroundColor: _lightGreyBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Earn More Winning Game Tokens',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text.rich(
              TextSpan(
                text: 'You can earn ',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: _darkerGreyText,
                  height: 1.4,
                ),
                children: [
                  TextSpan(
                    text: 'Free ',
                    style: GoogleFonts.poppins(
                      fontSize: 18, // Slightly larger for emphasis
                      fontWeight: FontWeight.w700,
                      color: Colors.black, // Darker for emphasis
                    ),
                  ),
                  TextSpan(
                    text: 'Game Tokens in two ways:',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: _darkerGreyText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // Way 1: Add Money to Shopping Credit
            Container(
              width: double.infinity, // Take full width
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _lightGreenCard,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '1. Get rewarded with free game token every time you add money to your shopping credit.',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: _darkerGreyText,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'EXAMPLE:',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _darkGreenText,
                    ),
                  ),
                  Text(
                    ' If you add Rs. 100 you will get',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: _darkerGreyText,
                    ),
                  ),
                  const SizedBox(height: 20),

                  _buildRewardRow(
                    label: 'Shopping credits',
                    iconPath: 'assets/icons/prontow_coin.png', // Assuming asset path
                    value: '100',
                  ),
                  const SizedBox(height: 15),
                  _buildRewardRow(
                    label: 'Game tokens (Free)',
                    iconPath: 'assets/g_logo1.png', // Assuming asset path
                    value: '100',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // "Top up Now" Button
            Center(
              child: _buildActionButton(
                label: 'Top up Now',
                color: _yellowishOrange,
                textColor: _deepOrangeText,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => AddMoneyScreen()), // Replace with your screen
                  );
                },
              ),
            ),
            const SizedBox(height: 30),

            // Way 2: Refer PRONTOW app
            Container(
              width: double.infinity, // Take full width
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _lightGreenCard,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '2. Refer PRONTOW app to your friends and earn 10 free game tokens on every successful referral.',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: _darkerGreyText,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // "Refer Now" Button
            Center(
              child: _buildActionButton(
                label: 'Refer Now',
                color: _darkGreenText, // Dark green button
                textColor: Colors.white,
                onPressed: () => _handleReferNow(context),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Helper method to build a reward row (Label | Icon Value)
  Widget _buildRewardRow({
    required String label,
    required String iconPath,
    required String value,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 150, // Fixed width for labels
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: _darkerGreyText,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Image.asset(iconPath,height: 30,width: 30,), // Reward icon
        const SizedBox(width: 8),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  // Helper method to build a standard action button
  Widget _buildActionButton({
    required String label,
    required Color color,
    required Color textColor,
    required VoidCallback onPressed,
  }) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}