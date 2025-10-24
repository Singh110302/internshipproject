import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../logic/auth_bloc.dart';
import '../logic/auth_event.dart';
import '../logic/auth_state.dart';

const Color _gradientTop = Color(0xFFE9F2D4);
const Color _gradientBottom = Color(0xFF5EC9A6);
const Color _logoTextColor = Color(0xFF0F4182);
const Color _headingColor = Color(0xFF20501F);
const Color _buttonGreen = Color(0xFF1E7A2C);
const Color _buttonShadow = Color(0x331E7A2C);
const Color _textFieldBorder = Color(0xFF0E5B3F);
const Color _textFieldFill = Color(0x33FFFFFF);
const Color _referralPanel = Color(0xFF2F8462);
const Color _referralBanner = Color(0xFF8BD2A5);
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
  bool _showReferralForm = false;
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
    setState(() {
      _showReferralForm = !_showReferralForm;
    });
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
      _showReferralForm = false;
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
      _showReferralForm = false;
    });
  }

  void _onTermsTap() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Terms of Use coming soon.')));
  }

  void _onPrivacyTap() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Privacy Policy coming soon.')),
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
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 250),
                                switchInCurve: Curves.easeOut,
                                switchOutCurve: Curves.easeIn,
                                child: _appliedReferralCode != null
                                    ? Container(
                                        key: const ValueKey('referral-banner'),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal:6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _referralBanner,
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
                                                    color: Colors.black87,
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
                                      )
                                    : _showReferralForm
                                    ? Container(
                                        key: const ValueKey('referral-form'),
                                        padding: const EdgeInsets.fromLTRB(
                                          20,
                                          20,
                                          20,
                                          24,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _referralPanel,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    'Referral Code',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                                InkWell(
                                                  onTap: _toggleReferralForm,
                                                  customBorder:
                                                      const CircleBorder(),
                                                  child: Container(
                                                    decoration:
                                                        const BoxDecoration(
                                                          color: Colors.white24,
                                                          shape:
                                                              BoxShape.circle,
                                                        ),
                                                    padding:
                                                        const EdgeInsets.all(6),
                                                    child: const Icon(
                                                      Icons.close,
                                                      size: 18,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 12),
                                            Text(
                                              'Enter Your Referral Code',
                                              style: GoogleFonts.poppins(
                                                fontSize: 13,
                                                color: Colors.white.withOpacity(
                                                  0.85,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            TextField(
                                              controller: _referralController,
                                              textCapitalization:
                                                  TextCapitalization.characters,
                                              decoration: InputDecoration(
                                                filled: true,
                                                fillColor: Colors.white70,
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                  borderSide: const BorderSide(
                                                    color: Colors.white38,
                                                  ),
                                                ),
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            14,
                                                          ),
                                                      borderSide:
                                                          const BorderSide(
                                                            color:
                                                                Colors.white24,
                                                          ),
                                                    ),
                                                focusedBorder:
                                                    OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            14,
                                                          ),
                                                      borderSide:
                                                          const BorderSide(
                                                            color: Colors.white,
                                                          ),
                                                    ),
                                              ),
                                              style: GoogleFonts.poppins(
                                                fontSize: 15,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const SizedBox(height: 18),
                                            SizedBox(
                                              width: double.infinity,
                                              child: ElevatedButton(
                                                onPressed: _applyReferralCode,
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: _buttonGreen,
                                                  foregroundColor:Colors.white,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        vertical: 15,
                                                      ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          30,
                                                        ),
                                                  ),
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
                                      )
                                    : Padding(
                                        key: const ValueKey(
                                          'apply-referral-button',
                                        ),
                                        padding: const EdgeInsets.only(
                                          bottom: 30,
                                        ),
                                        child: ElevatedButton(
                                          onPressed: _toggleReferralForm,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: _buttonGreen,
                                            foregroundColor: _buttonGreen,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 12,horizontal: 30
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              side: BorderSide(
                                                color: _buttonGreen.withOpacity(
                                                  0.8,
                                                ),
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
