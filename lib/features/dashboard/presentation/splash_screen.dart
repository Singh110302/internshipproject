import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/logic/auth_bloc.dart';
import '../../auth/logic/auth_event.dart';

const Color _lightGreenYellow = Color(0xFFE5F2D9);
const Color _tealAqua = Color(0xFF5EC9A6);
const Color _darkBlue = Color(0xFF143D69);

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate from splash to login after a delay
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      context.read<AuthBloc>().add(const AuthSplashCompleted());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // The main background gradient
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_lightGreenYellow, _tealAqua],
            stops: [0.3, 1.0], // Adjust stops to match the blend point
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Placeholder for the custom logo widget
              // Replace this with an Image.asset('assets/logo.png')
              // once you have the actual logo image saved.
              Image.asset(
                'assets/prontowlogo.png', // Ensure this path is correct
                height: 120,
              ),
              const SizedBox(height: 20),
              // "Prontow" text with the dark blue color and Poppins font
              Text(
                'Prontow',
                style: GoogleFonts.poppins(
                  fontSize: 36,
                  fontWeight: FontWeight.w600,
                  color: _darkBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
