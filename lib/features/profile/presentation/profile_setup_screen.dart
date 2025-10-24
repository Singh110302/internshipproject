import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart';
import '../../auth/logic/auth_bloc.dart';
import '../../auth/logic/auth_event.dart';
import '../../auth/logic/auth_state.dart';

// Colors for Profile UI
const Color _buttonGreen = Color(0xFF1E7A2C);
const Color _labelColor = Color(0xFF4C4C4C);
const Color _fieldBorder = Color(0xFFBDBDBD);
const Color _fieldText = Color(0xFF2F2F2F);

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
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: _labelColor,
          ),
        ),
        const SizedBox(height: 6),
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
          style: GoogleFonts.poppins(fontSize: 15, color: _fieldText),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _fieldBorder, width: 1.2),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _fieldBorder, width: 1.2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _buttonGreen, width: 1.6),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
        const SizedBox(height: 18),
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Profile page', style: GoogleFonts.roboto(fontSize: 18,fontWeight: FontWeight.w700)),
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
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 26,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'My Profile',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(height: 5),
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/profile1.png',
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.person,
                                    size: 44,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Divider(thickness: 1, color: Colors.grey),
                            const SizedBox(height: 10),
                            _buildTextField(
                              label: 'First Name',
                              initialValue: 'John Doe',
                              onChanged: (val) => _firstName = val,
                            ),
                            _buildTextField(
                              label: 'Gender',
                              initialValue: 'Male',
                              onChanged: (val) => _gender = val,
                              readOnly: true,
                            ),
                            _buildTextField(
                              label: 'Dob',
                              initialValue: '01/01/2025',
                              onChanged: (val) => _dob = val,
                              readOnly: true,
                            ),
                            _buildTextField(
                              label: 'Phone Number',
                              initialValue: phoneDisplay,
                              onChanged: (_) {},
                              keyboardType: TextInputType.phone,
                              readOnly: true,
                            ),
                            _buildTextField(
                              label: 'Address',
                              initialValue:
                                  'A-45, sector 53, GK, New Delhi-110021',
                              onChanged: (val) => _address = val,
                              keyboardType: TextInputType.multiline,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Fixed bottom button
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(
                    bottom: 40.0,
                    left: 20,
                    right: 20,
                  ),
                  child: ElevatedButton(
                    onPressed: state.isLoading
                        ? null
                        : () => _submitProfile(context, state),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _buttonGreen,
                      padding: const EdgeInsets.symmetric(vertical: 14.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.0),
                      ),
                      minimumSize: Size(MediaQuery.of(context).size.width, 50),
                    ),
                    child: state.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3.0,
                            ),
                          )
                        : Text(
                            'Continue',
                            style: GoogleFonts.roboto(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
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
