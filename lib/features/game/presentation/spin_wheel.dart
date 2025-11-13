import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/state/app_state.dart';

class SpinWinScreen extends StatefulWidget {
  const SpinWinScreen({super.key});

  @override
  State<SpinWinScreen> createState() => _SpinWinScreenState();
}

class _SpinWinScreenState extends State<SpinWinScreen> {
  late TextEditingController tokensController;
  String resultMessage = 'Enter tokens and spin to win!';
  bool isSpinning = false;

  @override
  void initState() {
    super.initState();
    tokensController = TextEditingController();
  }

  @override
  void dispose() {
    tokensController.dispose();
    super.dispose();
  }

  void _handleSpin() {
    if (isSpinning) return;

    final appState = context.read<AppState>();
    final availableTokens = appState.availableSpinTokens;

    final tokensText = tokensController.text.trim();
    if (tokensText.isEmpty || int.tryParse(tokensText) == null) {
      setState(() {
        resultMessage = 'Please enter a valid number of tokens';
      });
      return;
    }

    final tokens = int.parse(tokensText);
    if (tokens <= 0) {
      setState(() {
        resultMessage = 'Token amount must be greater than 0';
      });
      return;
    }

    if (tokens > availableTokens) {
      setState(() {
        resultMessage = 'Insufficient tokens. Available: ${availableTokens.toInt()}';
      });
      return;
    }

    // Simulate spin (this is a simplified version)
    final success = appState.useTokensForSpin(tokens.toDouble());
    if (!success) {
      setState(() {
        resultMessage = 'Failed to deduct tokens. Please try again.';
      });
      return;
    }

    setState(() {
      isSpinning = true;
      resultMessage = 'Spinning...';
    });

    // Simulate spin result after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        // Simulate random win (85-100% cash winnings)
        final winPercentages = [85, 90, 95, 100];
        final randomPercentage = winPercentages[DateTime.now().millisecond % winPercentages.length];
        final winAmount = (tokens * randomPercentage / 100);

        appState.addSpinWinnings(
          amount: winAmount,
          type: 'Cash Winnings',
          percentage: randomPercentage,
        );

        setState(() {
          isSpinning = false;
          resultMessage = '🎉 You won $randomPercentage% Cash Winnings!\n'
                         'Tokens Used: $tokens\n'
                         'Winnings Added: ${winAmount.toInt()} tokens!';
        });

        tokensController.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor:Color(0xFF2399F3),
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(72),
        child: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading:Padding(
              padding: const EdgeInsets.only(left: 12.0, top: 8.0, bottom: 8.0),
              child: Container(
               decoration: BoxDecoration(
                 color: Colors.white,
                 shape: BoxShape.circle,
             ),
            child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.black),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
    )
          ),
          title: const Text(
            'SPIN & WIN',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22),
          ),
          centerTitle: true,
          actions: [
            Consumer<AppState>(
              builder: (context, appState, _) {
                return Container(
                  color: Colors.white,
                  margin: const EdgeInsets.only(right: 15, top: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  child: Row(
                    children: [
                      Image.asset('assets/game/g_logo_new.png', width: 22, height: 22),
                      const SizedBox(width: 3),
                      Text(appState.availableSpinTokens.toInt().toString(),
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 17)),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
          child: Image.asset(
            'assets/game/spin_bg.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(color: Color(0xFF2399F3)),
          ),
      ),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Background image section - make it flexible
                  Container(
                    height: MediaQuery.of(context).size.height * 0.00,
                    width: double.infinity,
                    child: Image.asset(
                      'assets/game/spin_bg.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: MediaQuery.of(context).size.height * 0.2,
                        );
                      },
                    ),
                  ),

                  Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 1.0,
                        maxHeight: MediaQuery.of(context).size.height * 0.38,
                      ),
                      child: AspectRatio(
                        aspectRatio: 1.0,
                        child: Image.asset(
                          'assets/game/spin.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  // Instructions text
                  Consumer<AppState>(
                    builder: (context, appState, _) {
                      return Column(
                        children: [
                          Text(
                            'How Many Winning Tokens Would You Like\nTo Use For This Spin?',
                            style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Available: ${appState.availableSpinTokens.toInt()} tokens',
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      );
                    },
                  ),

                  // Token input field
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 2),
                    child: TextField(
                      controller: tokensController,
                      textInputAction: TextInputAction.done,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.lightBlue,
                        hintStyle: const TextStyle(color: Colors.black54),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(2),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  // Spin button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      shape: const CircleBorder(),
                    ),
                    onPressed: isSpinning ? null : _handleSpin,
                    child: Ink(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        // Optionally add a shadow/border here if you wish
                      ),
                      child: Container(
                        width: 180, // Set width/height as needed for your asset
                        height:180,
                        alignment: Alignment.center,
                        child: Image.asset(
                          'assets/game/spin_btn.png', // <-- Your spin button image asset
                          width: 180,
                          height: 180,
                        ),
                      ),
                    ),
                  ),

                  // Results/Message Box
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 22),
                    child: Container(
                      width: 340,
                      constraints: BoxConstraints(
                        minHeight: 180,
                        maxHeight: 180,
                      ),
                      decoration: BoxDecoration(
                        color: Color(0xFFE9FDEA),
                        borderRadius: BorderRadius.circular(2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26.withOpacity(0.07),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          resultMessage,
                          style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 18,
                              fontWeight: FontWeight.w600
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),

                  // Extra bottom padding for safe area
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
