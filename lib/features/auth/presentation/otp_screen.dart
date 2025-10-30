import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../logic/auth_bloc.dart';
import '../logic/auth_event.dart';
import '../logic/auth_state.dart';

const Color _gradientTop = Color(0xFFE9F2D4);
const Color _gradientBottom = Color(0xFF5EC9A6);
const Color _buttonGreen = Color(0xFF1E7A2C);
const Color _headlineText = Color(0xFF1D6A41);
const Color _phoneText = Color(0xFF1E7A2C);
const Color _otpUnderline = Color(0xFF2F87C7);
const Color _resendInactive = Color(0xFF1D5E44);
const Color _curveStroke = Color(0xFFE07C44);

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _otpControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );
  Timer? _timer;
  int _secondsRemaining = 30;
  bool _canResend = false;

  @override
  void dispose() {
    for (final controller in _otpControllers) {
      controller.dispose();
    }
    _timer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _secondsRemaining = 30;
      _canResend = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining == 0) {
        timer.cancel();
        setState(() {
          _canResend = true;
        });
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  void _resendOtp(BuildContext context) {
    if (!_canResend) {
      return;
    }
    // Clear OTP fields when requesting new OTP
    for (final controller in _otpControllers) {
      controller.clear();
    }
    context.read<AuthBloc>().add(const AuthRequestOtp());
    _startTimer();
  }

  void _editNumber(BuildContext context) {
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(const AuthEditMobileRequested());
  }

  String get _formattedTimer {
    final minutes = (_secondsRemaining ~/ 60).toString();
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  // Function to build the OTP input fields
  Widget _buildOtpField(int index) {
    return Expanded(

      child: Container(
        width: 56,
        height: 70,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: TextField(
          controller: _otpControllers[index],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 1,
          style: GoogleFonts.poppins(
            fontSize: 26,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            counterText: "",
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: Color(0xFF25A0D9),
                width: 2,
              ),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: _otpUnderline, width: 3),
            ),
            filled: false,
          ),
          onChanged: (value) {
            if (value.isNotEmpty && index < 3) {
              FocusScope.of(context).nextFocus();
            } else if (value.isEmpty && index > 0) {
              FocusScope.of(context).previousFocus();
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_gradientTop, _gradientBottom],
            stops: [0.35, 1.0],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _OtpCurvesPainter())),
            SafeArea(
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
                          duration: const Duration(seconds: 5),
                          action: state.errorMessage!.contains('expired') || 
                                 state.errorMessage!.contains('not generated')
                              ? SnackBarAction(
                                  label: 'Request New OTP',
                                  textColor: Colors.white,
                                  onPressed: () {
                                    _resendOtp(context);
                                  },
                                )
                              : null,
                        ),
                      );
                    }
                  },
                  builder: (context, state) {
                    final displayNumber = state.mobileNumber.isNotEmpty
                        ? '+91${state.mobileNumber}'
                        : '+91XXXXXXXXXX';

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 24),
                        Text(
                          'A 4 Digit OTP has Sent to your Number',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: _headlineText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              displayNumber,
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: _phoneText,
                              ),
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: () => _editNumber(context),
                              child: const Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: _phoneText,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 52),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            4,
                            (index) => _buildOtpField(index),
                          ),
                        ),
                        const SizedBox(height: 48),
                        ElevatedButton(
                          onPressed: state.isLoading
                              ? null
                              : () {
                                  final otp = _otpControllers
                                      .map((c) => c.text)
                                      .join();
                                  FocusScope.of(context).unfocus();
                                  context.read<AuthBloc>().add(
                                    AuthVerifyOtp(otp.trim()),
                                  );
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _buttonGreen,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(32),
                            ),
                            elevation: 0,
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
                                  'Submit',
                                  style: GoogleFonts.poppins(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                        const SizedBox(height: 18),
                        Center(
                          child: _canResend
                              ? TextButton(
                                  onPressed: () => _resendOtp(context),
                                  child: Text(
                                    'Resend OTP',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF199F84),
                                    ),
                                  ),
                                )
                              : Text(
                                  'Resend OTP in $_formattedTimer',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: Color(0xFF199F84),
                                  ),
                                ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OtpCurvesPainter extends CustomPainter {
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
