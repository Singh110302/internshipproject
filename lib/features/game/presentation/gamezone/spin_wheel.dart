import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

int userTokens = 218;

class SpinWinScreen extends StatelessWidget {
  const SpinWinScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tokensController = TextEditingController();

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
            Container(
              margin: const EdgeInsets.only(right: 15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.grey.shade300, width: 1), // optional
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset('assets/g_logo2.png', width: 38, height: 38),
                  Text(
                    userTokens.toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 17,
                    ),
                  ),
                  SizedBox(width: 8),
                ],
              ),
            )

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
                        aspectRatio: 1.3,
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
                  Text(
                    'How Many Winning Tokens Would You Like\nTo Use For This Spin?',
                    style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600
                    ),
                    textAlign: TextAlign.center,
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
                      backgroundColor: Colors.transparent, // For transparent bg if the icon has colors
                      elevation: 0, // Remove shadow if you want just the image
                      shape: CircleBorder(), // Set to 0 for image-only with no button padding
                    ),
                    onPressed: () {
                      // Implement spin logic
                    },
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
                      child: const Center(
                        child: Text(
                          '',
                          style: TextStyle(
                              color: Colors.black87,
                              fontSize: 20,
                              fontWeight: FontWeight.w500
                          ),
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
