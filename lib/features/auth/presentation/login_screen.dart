import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../logic/auth_bloc.dart';
import '../logic/auth_event.dart';
import '../logic/auth_state.dart';
import 'terms_conditions_screen.dart';
import 'privacy_policy_screen.dart';

const Color _gradientTop = Color(0xFFE9F2D4);
const Color _gradientBottom = Color(0xFF5EC9A6);
const Color _logoTextColor = Color(0xFF0F4182);
const Color _headingColor = Color(0xFF20501F);
const Color _buttonGreen = Color(0xFF1E7A2C);
const Color _buttonShadow = Color(0x331E7A2C);
const Color _textFieldBorder = Color(0xFF0E5B3F);
const Color _textFieldFill = Color(0x33FFFFFF);
const Color _referralPanel = Color(0xFF119D82);
const Color _referralBanner = Color(0xFF69CA6D);
const Color _curveStroke = Color(0xFFE07C44);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _referralController = TextEditingController();
  late final TapGestureRecognizer _termsTap;
  late final TapGestureRecognizer _privacyTap;
  String? _appliedReferralCode;

  @override
  void initState() {
    super.initState();
    _termsTap = TapGestureRecognizer()..onTap = _onTermsTap;
    _privacyTap = TapGestureRecognizer()..onTap = _onPrivacyTap;
  }

  @override
  void dispose() {
    _referralController.dispose();
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  void _toggleReferralForm() {
    FocusScope.of(context).unfocus();
    _showReferralModal();
  }

  void _showReferralModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.42,
          decoration: BoxDecoration(
            color: _referralPanel,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20,30,20,50),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Center(
                        child: Text(
                          'Referral Code',
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      customBorder: const CircleBorder(),
                      child: Container(
                        child: Image.asset('assets/icons/close_icon.png',height: 40,width: 40,),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 74),
                Text(
                  'Enter Your Referral Code',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _referralController,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Color(0xFFA8DBD1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    ),

                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _applyReferralCode();
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B5E20),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(32),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Apply',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _applyReferralCode() {
    final code = _referralController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a referral code before applying.'),
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _appliedReferralCode = code.toUpperCase();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Referral code "$code" applied.'),
        backgroundColor: Colors.green.shade700,
      ),
    );
  }

  void _clearReferralCode() {
    FocusScope.of(context).unfocus();
    setState(() {
      _appliedReferralCode = null;
      _referralController.clear();
    });
  }

  void _onTermsTap() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const TermsConditionsScreen(),
      ),
    );
  }

  void _onPrivacyTap() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const PrivacyPolicyScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_gradientTop, _gradientBottom],
                stops: [0.35, 1.0],
              ),
            ),
          ),
          Positioned.fill(child: CustomPaint(painter: _LoginCurvesPainter())),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32.0),
                      child: BlocConsumer<AuthBloc, AuthState>(
                        listenWhen: (previous, current) =>
                            previous.errorMessage != current.errorMessage &&
                            current.errorMessage != null,
                        listener: (context, state) {
                          if (state.errorMessage != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(state.errorMessage!),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        builder: (context, state) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: 60),
                              Center(
                                child: Column(
                                  children: [
                                    Image.asset(
                                      'assets/prontowlogo.png',
                                      height: 154,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Prontow',
                                      style: GoogleFonts.poppins(
                                        fontSize: 32,
                                        fontWeight: FontWeight.w600,
                                        color: _logoTextColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 38),
                              Center(
                                child: Text(
                                  'Login',
                                  style: GoogleFonts.poppins(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w600,
                                    color: _headingColor,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 28),
                              TextField(
                                onChanged: (value) => context
                                    .read<AuthBloc>()
                                    .add(AuthMobileNumberChanged(value)),
                                keyboardType: TextInputType.number,
                                maxLength: 10,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  color: Colors.black87,
                                ),
                                decoration: InputDecoration(
                                  counterText: '',
                                  hintText: 'Mobile Number',
                                  hintStyle: GoogleFonts.poppins(
                                    color: Colors.black54,
                                  ),
                                  filled: true,
                                  fillColor: _textFieldFill,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 18,
                                    horizontal: 20,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
                                      color: _textFieldBorder.withOpacity(0.75),
                                      width: 1.6,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
                                      color: _textFieldBorder.withOpacity(0.55),
                                      width: 1.4,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
                                      color: _textFieldBorder,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 50),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  boxShadow: state.isLoading
                                      ? []
                                      : [
                                          BoxShadow(
                                            color: _buttonShadow,
                                            offset: const Offset(0, 10),
                                            blurRadius: 18,
                                          ),
                                        ],
                                ),
                                child: ElevatedButton(
                                  onPressed: state.isLoading
                                      ? null
                                      : () {
                                          FocusScope.of(context).unfocus();
                                          context.read<AuthBloc>().add(
                                            const AuthRequestOtp(),
                                          );
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _buttonGreen,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(40),
                                    ),
                                    elevation: 0,
                                    disabledBackgroundColor: _buttonGreen
                                        .withOpacity(0.6),
                                  ),
                                  child: state.isLoading
                                      ? const SizedBox(
                                          width: 26,
                                          height: 26,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 3,
                                          ),
                                        )
                                      : Text(
                                          'Get OTP',
                                          style: GoogleFonts.poppins(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Center(
                                child: RichText(
                                  textAlign: TextAlign.center,
                                  text: TextSpan(
                                    text: 'By continuing, you agree to our ',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w400,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Terms of Use',
                                        style: GoogleFonts.poppins(
                                          color: _textFieldBorder,
                                          fontWeight: FontWeight.w600,
                                          decoration: TextDecoration.underline,
                                        ),
                                        recognizer: _termsTap,
                                      ),
                                      TextSpan(
                                        text: ' and ',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: Colors.white,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'Privacy Policy',
                                        style: GoogleFonts.poppins(
                                          color: _textFieldBorder,
                                          fontWeight: FontWeight.w600,
                                          decoration: TextDecoration.underline,
                                        ),
                                        recognizer: _privacyTap,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 60),
                              // Applied referral code banner
                              if (_appliedReferralCode != null)
                                Container(
                                  height: 34,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8
                                  ),
                                  decoration: BoxDecoration(
                                    color: _referralBanner,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Center(
                                          child: Text(
                                            'Referral code "${_appliedReferralCode!}" applied.',
                                            style: GoogleFonts.roboto(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: Color(0xFF09580C),
                                            ),
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: _clearReferralCode,
                                        icon: const Icon(
                                          Icons.close,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              // Referral button
                              if (_appliedReferralCode == null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: ElevatedButton(
                                    onPressed: _toggleReferralForm,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _buttonGreen,
                                      foregroundColor: _buttonGreen,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 30,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        side: BorderSide(
                                          color: _buttonGreen.withOpacity(0.8),
                                          width: 1.8,
                                        ),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: Text(
                                      'Apply Referral Code',
                                      style: GoogleFonts.roboto(
                                        fontSize: 18,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 10),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginCurvesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _curveStroke.withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final topPath = Path()
      ..moveTo(0, size.height * 0.08)
      ..cubicTo(
        size.width * 0.1,
        size.height * 0.02,
        size.width * 0.25,
        size.height * 0.13,
        size.width * 0.4,
        size.height * 0.07,
      )
      ..cubicTo(
        size.width * 0.55,
        size.height * 0.02,
        size.width * 0.7,
        size.height * 0.12,
        size.width,
        size.height * 0.06,
      );

    final bottomPath = Path()
      ..moveTo(0, size.height * 0.92)
      ..cubicTo(
        size.width * 0.18,
        size.height * 0.87,
        size.width * 0.35,
        size.height * 0.97,
        size.width * 0.5,
        size.height * 0.93,
      )
      ..cubicTo(
        size.width * 0.68,
        size.height * 0.88,
        size.width * 0.82,
        size.height * 0.97,
        size.width,
        size.height * 0.9,
      );

    canvas.drawPath(topPath, paint);
    canvas.drawPath(bottomPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
