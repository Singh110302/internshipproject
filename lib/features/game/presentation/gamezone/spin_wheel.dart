import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../core/state/app_state.dart';
import '../widgets/custom_spin_wheel.dart';

class SpinWinScreen extends StatefulWidget {
  const SpinWinScreen({super.key});

  @override
  State<SpinWinScreen> createState() => _SpinWinScreenState();
}

class _SpinWinScreenState extends State<SpinWinScreen>
    with SingleTickerProviderStateMixin {
  final tokensController = TextEditingController();
  late AnimationController _controller;
  late Animation<double> _animation;
  double _angle = 0;
  bool isSpinning = false;

  // Define wheel segments - 7 parts in random order
  final List<WheelSegment> wheelSegments = [
    WheelSegment(
      label: '85%',
      subLabel: 'Cash Winnings',
      backgroundColor: Color(0xFF795548), // Brown
      textColor: Colors.white,
      assetIcon: 'assets/money.png',
      value: 85,
      gameTokenText: '+15%\nGame Tokens',
      gameTokenIcon: 'assets/g_logo2.png',
    ),
    WheelSegment(
      label: '100%',
      subLabel: 'Cash Winnings',
      backgroundColor: Color(0xFF4CAF50), // Green
      textColor: Colors.white,
      assetIcon: 'assets/money.png',
      value: 100,
    ),
    WheelSegment(
      label: '90%',
      subLabel: 'Cash Winnings',
      backgroundColor: Color(0xFFFF5722), // Orange
      textColor: Colors.white,
      assetIcon: 'assets/money.png',
      value: 90,
      gameTokenText: '+10%\nGame Tokens',
      gameTokenIcon: 'assets/g_logo2.png',
    ),
    WheelSegment(
      label: '100%',
      subLabel: 'Cash Winnings',
      backgroundColor: Color(0xFF1565C0), // Blue
      textColor: Colors.white,
      assetIcon: 'assets/money.png',
      value: 100,
    ),
    WheelSegment(
      label: '80%',
      subLabel: 'Cash Winnings',
      backgroundColor: Color(0xFF212121), // Dark
      textColor: Colors.white,
      assetIcon: 'assets/money.png',
      value: 80,
      gameTokenText: '+20%\nGame Tokens',
      gameTokenIcon: 'assets/g_logo2.png',
    ),
    WheelSegment(
      label: '95%',
      subLabel: 'Cash Winnings',
      backgroundColor: Color(0xFF7B1FA2), // Purple
      textColor: Colors.white,
      assetIcon: 'assets/money.png',
      value: 95,
      gameTokenText: '+5%\nGame Tokens',
      gameTokenIcon: 'assets/g_logo2.png',
    ),
    WheelSegment(
      label: '100%',
      subLabel: 'Cash Winnings',
      backgroundColor: Color(0xFF2E7D32), // Dark green
      textColor: Colors.white,
      assetIcon: 'assets/money.png',
      value: 100,
    ),
  ];
  
  String resultMessage = 'Spin to see your reward!';
  WheelSegment? lastWinningSegment;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    tokensController.dispose();
    super.dispose();
  }

  void _clearAnimationListeners() {
    _controller.clearListeners();
    _controller.clearStatusListeners();
  }

  void spinWheel() {
    if (isSpinning) return;

    final appState = context.read<AppState>();
    final availableTokens = appState.availableSpinTokens;

    final tokensText = tokensController.text.trim();
    if (tokensText.isEmpty || int.tryParse(tokensText) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a valid number of tokens'),
          backgroundColor: Colors.red.shade600,
        ),
      );
      return;
    }

    final tokens = int.parse(tokensText);
    if (tokens <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Token amount must be greater than 0'),
          backgroundColor: Colors.red.shade600,
        ),
      );
      return;
    }

    if (tokens > availableTokens) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Insufficient tokens. Available: ${availableTokens.toInt()}'),
          backgroundColor: Colors.red.shade600,
        ),
      );
      return;
    }

    // Deduct tokens before starting animation
    final success = appState.useTokensForSpin(tokens.toDouble());
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to deduct tokens. Please try again.'),
          backgroundColor: Colors.red.shade600,
        ),
      );
      return;
    }

    setState(() {
      isSpinning = true;
      resultMessage = 'Spinning...';
    });

    // Clear any existing listeners
    _clearAnimationListeners();

    final random = Random();
    
    // Calculate segment angle
    final segmentAngle = (2 * pi) / wheelSegments.length;
    
    // Choose a random segment to land on
    final randomSegmentIndex = random.nextInt(wheelSegments.length);
    
    // Calculate the angle to the center of the chosen segment
    final targetSegmentCenter = (randomSegmentIndex * segmentAngle) + (segmentAngle / 2);
    
    // Generate extra rotations for visual effect
    final extraRotations = 5 + random.nextDouble() * 5; // 5-10 full rotations
    
    // Calculate total rotation to land exactly at segment center
    final totalRotation = (extraRotations * 2 * pi) - targetSegmentCenter;

    _animation = Tween<double>(
      begin: _angle,
      end: _angle + totalRotation,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    // Add animation listener
    void animationListener() {
      if (mounted) {
        setState(() {
          _angle = _animation.value;
        });
      }
    }
    _animation.addListener(animationListener);

    // Add status listener for completion
    void statusListener(AnimationStatus status) {
      if (status == AnimationStatus.completed && mounted) {
        // Get the actual winning segment based on where the wheel stopped
        final actualWinningSegment = getCurrentWinningSegment();
        
        // Calculate winnings
        final winAmount = (tokens * actualWinningSegment.value / 100);
        
        // Add winnings to appropriate balance
        appState.addSpinWinnings(
          amount: winAmount,
          type: actualWinningSegment.subLabel,
          percentage: actualWinningSegment.value.toInt(),
        );
        
        setState(() {
          isSpinning = false;
          lastWinningSegment = actualWinningSegment;
          
          if (actualWinningSegment.subLabel.contains('Cash')) {
            resultMessage = '🎉 You won ${actualWinningSegment.label} Cash Winnings!\n'
                           'Tokens Used: $tokens\n'
                           'Winnings Added: ${winAmount.toInt()} tokens!';
          } else {
            resultMessage = '⭐ You won ${actualWinningSegment.label} Game Tokens!\n'
                           'Tokens Used: $tokens\n'
                           'Tokens Added: ${winAmount.toInt()} tokens!';
          }
        });
        
        tokensController.clear();
        
        // Remove listeners after completion
        _animation.removeListener(animationListener);
        _controller.removeStatusListener(statusListener);
      }
    }
    _controller.addStatusListener(statusListener);

    // Start animation
    _controller.forward(from: 0);
  }

  WheelSegment getCurrentWinningSegment() {
    // Calculate which segment is currently at the top (where the pointer is pointing)
    final normalizedAngle = (_angle % (2 * pi) + 2 * pi) % (2 * pi);
    final segmentAngle = (2 * pi) / wheelSegments.length;
    
    // Since the wheel now always stops at segment centers, we can be more precise
    // Calculate which segment is at the top pointer position
    final segmentIndex = ((2 * pi - normalizedAngle) / segmentAngle).round() % wheelSegments.length;
    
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
                  onPressed: () => Navigator.of(context).pop()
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
            Consumer<AppState>(
              builder: (context, appState, _) {
                return Container(
                  margin: const EdgeInsets.only(right: 15),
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
                      Image.asset('assets/g_logo2.png', width: 38, height: 38),
                      Text(
                        appState.availableSpinTokens.toInt().toString(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                );
              },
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

                        // Winning Pointer at the top - determines the winning segment
                        Positioned(
                          top: 4,
                          child: Container(
                            width: 0,
                            height: 0,
                            child: CustomPaint(
                              painter: WinningPointerPainter(),
                              size: Size(40, 50),
                            ),
                          ),
                        ),
                        
                        // Pointer label for clarity
                        Positioned(
                          top: -25,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              'WIN',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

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
                              fontWeight: FontWeight.w600,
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
                    padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 2),
                    child: TextField(
                      controller: tokensController,
                      textInputAction: TextInputAction.done,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.lightBlue.shade100,
                        hintText: 'Enter tokens',
                        hintStyle: const TextStyle(color: Colors.black54),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 2),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(2),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  // Spin button
                  GestureDetector(
                    onTap: isSpinning ? null : spinWheel,
                    child: Container(
                      width: 160,
                      height: 160,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                      ),
                      child: Image.asset(
                        'assets/game/spin_btn.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Results/Message Box
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 0, horizontal: 22),
                    child: Container(
                      width: 340,
                      height: 120,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9FDEA),
                        borderRadius: BorderRadius.circular(8),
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
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
