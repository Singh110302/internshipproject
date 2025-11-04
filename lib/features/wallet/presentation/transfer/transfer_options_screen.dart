import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prontow_flutter_app/features/wallet/presentation/transfer/ConvertToCredits.dart';
import 'package:prontow_flutter_app/features/wallet/presentation/transfer/WithdrawToBank.dart';

class TransferOptionsScreen extends StatelessWidget {
  const TransferOptionsScreen({super.key});

  static const Color _primaryGreen = Color(0xFF0B5B29);
  static const Color _cardGreen = Color(0xFFE6F9E1);
  static const Color _chipGreen = Color(0xFF0B5B29);
  static const Color _mutedText = Color(0xFF6B7280);
  static const Color _divider = Color(0xFFE5E7EB);
  static const Color _indicator = Color(0xFF72DE66);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, size: 18),
          color: Colors.black,
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Transfer Option',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Center(
              child: RichText(
                maxLines: 2,
                textAlign: TextAlign.center,
                text: TextSpan(
                  text: 'You can use ',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  children: [
                    TextSpan(
                      text: '💵 Cash Winnings ',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: _primaryGreen,
                      ),
                    ),
                    const TextSpan(text: 'in two ways:',style: TextStyle(
                      fontSize: 18
                    )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
            _TransferOptionCard(
              title: 'Withdraw to Bank/ UPI',
              description:
                  '(Complete XP Points target to get 100% TDS rewards back as Free Game Token )',
              icon: Icons.account_balance,
              trailingLabel: '30% TDS applies',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => WithdrawToBankScreen()),
                );
              },
            ),
            const SizedBox(height: 30),
            _TransferOptionCard(
              title: 'Convert to Shopping credits',
              description:
                  '(Get rewarded with free game token equal to your converted Shopping Credits)',
              iconAsset: 'assets/icons/prontow_coin.png',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ConvertToCreditsScreen()),
                );
              },
            ),
            const SizedBox(height: 70),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {},
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      flex: 14,
                      child: Text(
                        'Need Help',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.chevron_right, color: Colors.black,size: 28),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 34),
            Container(

              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Color(0xFFD6FFDC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withOpacity(0.8)
                ),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Row(
                    children: [
                      Text(
                        'YOUR CURRENT XP LEVEL',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color:Colors.black
                        ),
                      ),
                      Spacer(),
                      Text(
                        '20/100',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      minHeight: 18,
                      value: 0.3,
                      backgroundColor: _divider,
                      valueColor: const AlwaysStoppedAnimation<Color>(_indicator),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.star, size: 20, color: Colors.yellow),
                      label: Text(
                        'Earn XP',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryGreen,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 6,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )

          ],
        ),
      ),
    );
  }
}

class _TransferOptionCard extends StatelessWidget {
  const _TransferOptionCard({
    required this.title,
    required this.description,
    required this.onTap,
    this.trailingLabel,
    this.icon,
    this.iconAsset,
  });

  final String title;
  final String description;
  final VoidCallback onTap;
  final String? trailingLabel;
  final IconData? icon;
  final String? iconAsset;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: Colors.grey.shade400,
          width: 1.3,
        ),
      ),
      child: Material(
        color: TransferOptionsScreen._cardGreen,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(8, trailingLabel != null ? 16 : 16, 16, 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Text Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(width: 20),
                              Center(
                                child: iconAsset != null
                                    ? Image.asset(iconAsset!, width: 30, height: 30)
                                    : Icon(icon, color: Colors.black87, size: 30),
                              ),
                              const SizedBox(width: 40),
                              Expanded(
                                child: Container(
                                  child: Text(
                                    maxLines: 5,
                                    description,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: TransferOptionsScreen._mutedText,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: const Icon(Icons.chevron_right, color: Colors.black54, size: 30),
                    ),
                  ],
                ),
              ),

              if (trailingLabel != null)
                ///Tds Banner
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: TransferOptionsScreen._chipGreen,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                        topRight: Radius.circular(12), // Match parent radius
                      ),
                    ),
                    child: Text(
                      trailingLabel!,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
