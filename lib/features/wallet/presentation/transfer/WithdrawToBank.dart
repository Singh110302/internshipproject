import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prontow_flutter_app/features/wallet/presentation/transfer/withdraw_success.dart';


const Color _mainGreen = Color(0xFF4CAF50);
const Color _darkGreen = Color(0xFF1B5E20);
const Color _lightGreen = Color(0xFFDAFFDD);
const Color _winningsChipGreen = Color(0xFF388E3C);
const Color _maxLabelGreen = Color(0xFF66BB6A);
const Color _errorRed = Color(0xFFD32F2F);
const Color _infoGrey = Color(0xFF616161);
const Color _accentPink = Color(0xFFE91E63);


Widget _buildWinningsChip(String balance) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: _lightGreen,
      borderRadius: BorderRadius.circular(100),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/money.png', width: 20, height: 20),
        const SizedBox(width: 6),
        Text(
          'Winnings balance Rs.$balance',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _winningsChipGreen,
          ),
        ),
      ],
    ),
  );
}

class WithdrawToBankScreen extends StatelessWidget {
  const WithdrawToBankScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Withdraw to Bank',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline, color: _mainGreen),
            onPressed: () {},
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 30),
                  _buildWinningsChip('218'),
                  const SizedBox(height: 40),

                  // Amount Display (Rs. 100)
                  Text(
                    '₹ 100',
                    style: GoogleFonts.poppins(
                      fontSize: 60,
                      fontWeight: FontWeight.w700,
                      color: _darkGreen,
                    ),
                  ),
                  Container(
                    width:200,
                    height: 3,
                    color: _lightGreen,
                  ),
                  const SizedBox(height: 20),

                  // Tax Info
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'After Govt. Tax ',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: _infoGrey,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        '₹70',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: _darkGreen,
                          decoration: TextDecoration.underline,
                          decorationStyle: TextDecorationStyle.dotted,
                          decorationColor: _darkGreen,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(Icons.help_outlined, color:_winningsChipGreen, size: 18),
                    ],
                  ),
                  const SizedBox(height: 30),


                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 10,vertical: 10),
                        decoration: BoxDecoration(
                          color:Color(0x33DAFFDD),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: _maxLabelGreen, width: 1.5),
                        ),
                        height: 70,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            const SizedBox(width: 55),

                            Container(
                              decoration: BoxDecoration(
                                  color:_maxLabelGreen ,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.white,width: 1)
                              ),
                              height: 50,
                              width: 180,
                              child: Expanded(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center, // Center the tokens within the available space
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                                      decoration: BoxDecoration(
                                        color:_maxLabelGreen ,
                                        borderRadius: BorderRadius.circular(100),
                                        border: Border.all(color: Colors.white,width: 1)
                                      ),
                                      child: Row(
                                        children: [
                                          Image.asset('assets/icons/prontow_coin.png', width: 20, height: 20),
                                          const SizedBox(width: 4),
                                          Text('100', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: _darkGreen)),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(width: 8),
                                    const Text('+', style: TextStyle(color: _infoGrey, fontSize: 18)),
                                    const SizedBox(width: 8),

                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 0),
                                      decoration: BoxDecoration(
                                        color: _maxLabelGreen,
                                        borderRadius: BorderRadius.circular(100),
                                          border: Border.all(color: Colors.white,width: 1)
                                      ),
                                      child: Row(
                                        children: [
                                          Image.asset('assets/g_logo1.png',width: 28, height: 28,fit: BoxFit.cover,),
                                          Text('100', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: _darkGreen)),
                                          SizedBox(width: 2,)
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                             SizedBox(width: 4),
                            ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _darkGreen,
                                minimumSize: const Size(40, 36),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                padding: const EdgeInsets.symmetric(horizontal: 12,),
                              ),
                              child: Text(
                                'Claim',
                                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Positioned(
                        top: -10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), // Reduced vertical padding
                          decoration: BoxDecoration(
                            color: _darkGreen, // Darker background to match image
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Max Value',
                            style: GoogleFonts.poppins(
                              fontSize: 12, // Increased font size slightly
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),

                      Positioned(
                        top: 20,
                        left: 10,
                        child: Image.asset('assets/icons/prontow_coin.png', width: 60, height: 45), // Large size
                      ),
                    ],
                  ),

                  const SizedBox(height: 5),

                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Color(0x33DAFFDD),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _maxLabelGreen, width: 1.5), // Changed border color/width
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 20,
                          height: 25,
                          decoration: BoxDecoration(
                            color: _infoGrey.withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              '!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Good news! You can claim this TDS when filing your income tax return.',
                            style: GoogleFonts.poppins(
                              fontSize: 14, // Slightly increased font size
                              fontWeight: FontWeight.w500,
                              color: _darkGreen, // Changed text color to dark green
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),


          Padding(
            padding: const EdgeInsets.all(20.0),
            child: SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => WithdrawalSuccessScreen()));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _darkGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  'Withdraw',
                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}