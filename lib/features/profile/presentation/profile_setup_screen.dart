import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart';
import '../../auth/logic/auth_bloc.dart';
import '../../auth/logic/auth_event.dart';
import '../../auth/logic/auth_state.dart';

// Colors for Profile UI
const Color _buttonGreen = Color(
  0xFF4CAF50,
); // The bright green for the Continue button

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  String _firstName = '';
  String _gender = 'Male';
  String _dob = '01/01/2025';
  String _address = '';

  Widget _buildTextField({
    required String label,
    required String initialValue,
    required Function(String) onChanged,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700]),
        ),
        const SizedBox(height: 4),
        TextFormField(
          initialValue: initialValue,
          readOnly: readOnly,
          keyboardType: keyboardType,
          onChanged: onChanged,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your $label';
            }
            return null;
          },
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: Colors.grey[100],
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  void _submitProfile(BuildContext context, AuthState state) {
    if (_formKey.currentState!.validate()) {
      final firstName = _firstName.isEmpty ? 'John Doe' : _firstName;
      final address = _address.isEmpty
          ? 'A-45, sector 53, GK, New Delhi-110021'
          : _address;

      context.read<AppState>().updateUserProfile(
            firstName: firstName,
            address: address,
            gender: _gender,
            dob: _dob,
            phone: state.mobileNumber.isNotEmpty
                ? '+91 ${state.mobileNumber}'
                : null,
          );

      context.read<AuthBloc>().add(
            AuthProfileSubmitted(
              firstName: firstName,
              gender: _gender,
              dob: _dob,
              address: address,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile page', style: GoogleFonts.poppins()),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final phoneDisplay = state.mobileNumber.isNotEmpty
              ? '+91 ${state.mobileNumber}'
              : '+91 8596857485';

          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Profile',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Profile Image Placeholder
                      Center(
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey[300],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/profile.png',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.person,
                                size: 40,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),

                      _buildTextField(
                        label: 'First Name',
                        initialValue: 'John Doe',
                        onChanged: (val) => _firstName = val,
                      ),

                      // Gender Dropdown (Simulated text field for design matching)
                      _buildTextField(
                        label: 'Gender',
                        initialValue: 'Male',
                        onChanged: (val) => _gender = val,
                        readOnly: true, // Typically a dropdown
                      ),

                      _buildTextField(
                        label: 'Dob',
                        initialValue: '01/01/2025',
                        onChanged: (val) => _dob = val,
                        readOnly: true, // Typically a date picker
                      ),

                      _buildTextField(
                        label: 'Phone Number',
                        initialValue: phoneDisplay,
                        onChanged: (_) {}, // Read-only from login
                        keyboardType: TextInputType.phone,
                        readOnly: true,
                      ),

                      _buildTextField(
                        label: 'Address',
                        initialValue: 'A-45, sector 53, GK, New Delhi-110021',
                        onChanged: (val) => _address = val,
                        keyboardType: TextInputType.multiline,
                      ),

                      const SizedBox(
                        height: 100,
                      ), // Space for the floating button
                    ],
                  ),
                ),
              ),

              // Fixed bottom button
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(
                    bottom: 20.0,
                    left: 20,
                    right: 20,
                  ),
                  child: ElevatedButton(
                    onPressed: state.isLoading
                        ? null
                        : () => _submitProfile(context, state),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _buttonGreen,
                      padding: const EdgeInsets.symmetric(vertical: 18.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      minimumSize: Size(MediaQuery.of(context).size.width, 50),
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
                            'Continue',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
