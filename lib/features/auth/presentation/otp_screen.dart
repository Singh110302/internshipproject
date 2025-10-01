import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../logic/auth_bloc.dart';
import '../logic/auth_event.dart';
import '../logic/auth_state.dart';

// Colors reused
const Color _lightGreenYellow = Color(0xFFE5F2D9);
const Color _tealAqua = Color(0xFF5EC9A6);
const Color _buttonGreen = Color(
  0xFF4CAF50,
); // Using dark blue for button for contrast on this background
const Color _resendText = Color(0xFF8B0000); // Reddish-brown for contrast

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

  @override
  void dispose() {
    for (final controller in _otpControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  // Function to build the OTP input fields
  Widget _buildOtpField(int index) {
    return Container(
      width: 45,
      height: 60,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      child: TextField(
        controller: _otpControllers[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          counterText: "",
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white, width: 2),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: _buttonGreen, width: 3),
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
            colors: [_lightGreenYellow, _tealAqua],
            stops: [0.35, 1.0],
          ),
        ),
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
            final displayNumber = state.mobileNumber.isNotEmpty
                ? '+91 ${state.mobileNumber}'
                : '+91XXXXXXXXXX';

            return Column(
              children: [
                const SizedBox(height: 120),
                // Header Text
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40.0),
                  child: Text(
                    'A 4 Digit OTP has Sent to your Number\n$displayNumber',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                const SizedBox(height: 50),

                // OTP Input Fields
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (index) => _buildOtpField(index)),
                ),

                const SizedBox(height: 40),

                // Submit Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40.0),
                  child: ElevatedButton(
                    onPressed: state.isLoading
                        ? null
                        : () {
                            final otp = _otpControllers
                                .map((c) => c.text)
                                .join();
                            context.read<AuthBloc>().add(
                              AuthVerifyOtp(otp.trim()),
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _buttonGreen,
                      padding: const EdgeInsets.symmetric(
                        vertical: 15.0,
                        horizontal: 20.0,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    child: state.isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3.0,
                            ),
                          )
                        : Text(
                            'Submit',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 15),

                // Resend OTP Timer
                Text(
                  'Resend OTP In 0:15',
                  style: GoogleFonts.poppins(fontSize: 14, color: _resendText),
                ),

                // NOTE: The full keyboard UI from the screenshot is a system keyboard,
                // not implemented here. We rely on the native soft keyboard.
              ],
            );
          },
        ),
      ),
    );
  }
}
