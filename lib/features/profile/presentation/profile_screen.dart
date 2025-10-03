import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prontow_flutter_app/features/profile/presentation/profile_setup_screen.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/state/app_state.dart';
import '../../auth/logic/auth_bloc.dart';

// Define the colors for a modern look
const Color _primaryColor = Color(0xFF143D69); // Deep Blue/Green (used for text/icons)
const Color _accentColor = Color(0xFF4CAF50);  // Bright Green (used for edit button/highlights)
const Color _backgroundColor = Color(0xFFF5F7FA); // Light subtle background
const Color _cardColor = Colors.white;

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch for changes in AppState, specifically userProfile and mobileNumber
    final appState = context.watch<AppState>();
    final profile = appState.userProfile;
    // Assuming mobileNumber is stored in AppState after OTP

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: _cardColor,
        elevation: 0,
        title: Text(
          'My Profile',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: _primaryColor, fontSize: 20),
        ),
        centerTitle: true,
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ProfileSetupScreen(),
                ),
              );
            },
            icon: const Icon(Icons.edit_outlined, size: 20, color: _accentColor),
            label: Text(
              'Edit',
              style: GoogleFonts.poppins(color: _accentColor, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // --- Elevated Profile Header Section ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              decoration: const BoxDecoration(
                color: _cardColor,
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFFE0E5EB),
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _backgroundColor,
                      border: Border.all(color: _primaryColor.withOpacity(0.2), width: 3),
                    ),
                    child: const Icon(Icons.person_rounded, size: 50, color: _primaryColor),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    _fallback(profile['firstName']),
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: _primaryColor,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // --- Details Tiles Section ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  _buildInfoTile(Icons.person_outline, 'Full Name', profile['firstName']),
                  _buildInfoTile(Icons.phone_android_outlined, 'Phone Number', profile['phone']),
                  _buildInfoTile(Icons.male_outlined, 'Gender', profile['gender']),
                  _buildInfoTile(Icons.cake_outlined, 'Date of Birth', profile['dob']),
                  _buildInfoTile(
                    Icons.location_on_outlined,
                    'Address',
                    profile['address'],
                    isMultiline: true,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await context.read<AuthBloc>().logOut();
                        if (!context.mounted) return;
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                      icon: const Icon(Icons.logout),
                      label: Text(
                        'Logout',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String? value, {bool isMultiline = false}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: isMultiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          // Icon on the left
          Icon(icon, size: 24, color: _accentColor),
          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _fallback(value),
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _primaryColor,
                    height: isMultiline ? 1.4 : 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _fallback(String? value, {String fallback = 'Not provided'}) {
    if (value == null || value.trim().isEmpty) {
      return fallback;
    }
    return value;
  }
}
