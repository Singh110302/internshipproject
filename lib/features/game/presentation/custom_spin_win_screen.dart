import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'widgets/custom_spin_wheel.dart';

int userTokens = 218;

class CustomSpinWinScreen extends StatefulWidget {
  const CustomSpinWinScreen({super.key});

  @override
  State<CustomSpinWinScreen> createState() => _CustomSpinWinScreenState();
}

class _CustomSpinWinScreenState extends State<CustomSpinWinScreen>
    with SingleTickerProviderStateMixin {
  final tokensController = TextEditingController();
  late AnimationController _controller;
  late Animation<double> _animation;
  double _angle = 0;
  bool isSpinning = false;
  String resultMessage = 'Spin to see your reward!';
  WheelSegment? lastWinningSegment;

  // Define wheel segments matching the image design
  final List<WheelSegment> wheelSegments = [
    WheelSegment(
      label: '100%',
      subLabel: 'Cash Winnings',
      backgroundColor: Color(0xFF4CAF50), // Green
      textColor: Colors.white,
      icon: Icons.attach_money,
      value: 100,
    ),
    WheelSegment(
      label: '85%',
      subLabel: 'Cash Winnings',
      backgroundColor: Color(0xFF2E7D32), // Dark green
      textColor: Colors.white,
      icon: Icons.monetization_on,
      value: 85,
    ),
    WheelSegment(
      label: '95%',
      subLabel: 'Cash Winnings',
      backgroundColor: Color(0xFF212121), // Dark
      textColor: Colors.white,
      icon: Icons.attach_money,
      value: 95,
    ),
    WheelSegment(
      label: '100%',
      subLabel: 'Cash Winnings',
      backgroundColor: Color(0xFF1565C0), // Blue
      textColor: Colors.white,
      icon: Icons.monetization_on,
      value: 100,
    ),
    WheelSegment(
      label: '90%',
      subLabel: 'Cash Winnings',
      backgroundColor: Color(0xFF7B1FA2), // Purple
      textColor: Colors.white,
      icon: Icons.attach_money,
      value: 90,
    ),
    WheelSegment(
      label: '15%',
      subLabel: 'Game Tokens',
      backgroundColor: Color(0xFF4CAF50), // Green
      textColor: Colors.white,
      icon: Icons.stars,
      value: 15,
    ),
    WheelSegment(
      label: '5%',
      subLabel: 'Game Tokens',
      backgroundColor: Color(0xFF2E7D32), // Dark green
      textColor: Colors.white,
      icon: Icons.stars,
      value: 5,
    ),
    WheelSegment(
      label: '20%',
      subLabel: 'Game Tokens',
      backgroundColor: Color(0xFF212121), // Dark
      textColor: Colors.white,
      icon: Icons.stars,
      value: 20,
    ),
    WheelSegment(
      label: '10%',
      subLabel: 'Game Tokens',
      backgroundColor: Color(0xFF7B1FA2), // Purple
      textColor: Colors.white,
      icon: Icons.stars,
      value: 10,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    tokensController.dispose();
    super.dispose();
  }

  void spinWheel() {
    if (isSpinning) return;

    final tokensText = tokensController.text.trim();
    if (tokensText.isEmpty || int.tryParse(tokensText) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter a valid number of tokens')),
      );
      return;
    }

    final tokens = int.parse(tokensText);
    if (tokens <= 0 || tokens > userTokens) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid token amount')),
      );
      return;
    }

    setState(() {
      isSpinning = true;
      resultMessage = 'Spinning...';
    });

    final random = Random();
    final winningIndex = random.nextInt(wheelSegments.length);
    final winningSegment = wheelSegments[winningIndex];

    // Calculate the angle to land on the winning segment
    // The pointer is at the top (12 o'clock), so we need to calculate accordingly
    final segmentAngle = (2 * pi) / wheelSegments.length;
    final targetAngle = (winningIndex * segmentAngle) + (segmentAngle / 2);
    
    // Add extra rotations for effect
    final extraRotations = 5 + random.nextDouble() * 3; // 5-8 rotations
    final totalRotation = (extraRotations * 2 * pi) - targetAngle;

    _animation = Tween<double>(
      begin: _angle,
      end: _angle + totalRotation,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    _controller.forward(from: 0);

    _animation.addListener(() {
      setState(() {
        _angle = _animation.value;
      });
    });

    // Listen for animation completion
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          isSpinning = false;
          lastWinningSegment = winningSegment;
          
          if (winningSegment.subLabel.contains('Cash')) {
            final winAmount = (tokens * winningSegment.value / 100).round();
            resultMessage = '🎉 You won ${winningSegment.label} Cash Winnings!\nYou earned $winAmount coins!';
            userTokens += winAmount;
          } else {
            final tokenAmount = (tokens * winningSegment.value / 100).round();
            resultMessage = '⭐ You won ${winningSegment.label} Game Tokens!\nYou earned $tokenAmount tokens!';
            userTokens += tokenAmount;
          }
        });
        
        // Deduct the spin cost
        userTokens -= tokens;
        tokensController.clear();
      }
    });
  }

  WheelSegment getWinningSegment() {
    // Calculate which segment the pointer is pointing to
    final normalizedAngle = (_angle % (2 * pi) + 2 * pi) % (2 * pi);
    final segmentAngle = (2 * pi) / wheelSegments.length;
    final segmentIndex = ((2 * pi - normalizedAngle + segmentAngle / 2) / segmentAngle).floor() % wheelSegments.length;
    return wheelSegments[segmentIndex];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFF2399F3),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(72),
        child: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: Padding(
            padding: const EdgeInsets.only(left: 12.0, top: 8.0, bottom: 8.0),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.black),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ),
          title: const Text(
            'SPIN & WIN',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22),
          ),
          centerTitle: true,
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 15, top: 12),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.grey.shade300, width: 1),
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
                  Image.asset('assets/g_logo2.png', width: 22, height: 22),
                  const SizedBox(width: 3),
                  Text(
                    userTokens.toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 17,
                    ),
                  ),
                ],
              ),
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
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: const Color(0xFF2399F3)),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Custom Spin Wheel with Pointer
                  Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Custom Wheel
                        AnimatedBuilder(
                          animation: _controller,
                          builder: (context, child) {
                            return CustomSpinWheel(
                              size: MediaQuery.of(context).size.width * 0.8,
                              segments: wheelSegments,
                              onSpinComplete: (segment) {},
                              isSpinning: isSpinning,
                              currentAngle: _angle,
                            );
                          },
                        ),

                        // Stationary Pointer
                        Positioned(
                          top: -20,
                          child: SpinWheelPointer(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Instructions text
                  Text(
                    'How Many Winning Tokens Would You Like\nTo Use For This Spin?',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 10),

                  // Token input field
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                    child: TextField(
                      controller: tokensController,
                      textInputAction: TextInputAction.done,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        hintText: ' (max $userTokens)',
                        hintStyle: const TextStyle(color: Colors.black54),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Spin button
                  GestureDetector(
                    onTap: isSpinning ? null : spinWheel,
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: isSpinning 
                            ? [Colors.grey, Colors.grey.shade600] 
                            : [Color(0xFFFFD700), Color(0xFFFF8C00)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          isSpinning ? 'SPINNING...' : 'SPIN',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Results/Message Box
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(minHeight: 100),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9FDEA),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: lastWinningSegment?.backgroundColor ?? Colors.green,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: Text(
                            resultMessage,
                            style: GoogleFonts.poppins(
                              color: Colors.black87,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}