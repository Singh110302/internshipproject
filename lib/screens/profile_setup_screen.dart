import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';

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

  void _submitProfile(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      final appState = Provider.of<AppState>(context, listen: false);

      final profileData = {
        'firstName': _firstName.isEmpty ? 'John Doe' : _firstName,
        'gender': _gender,
        'dob': _dob,
        'address': _address.isEmpty
            ? 'A-45, sector 53, GK, New Delhi-110021'
            : _address,
      };

      appState.completeProfileSetup(profileData);

      // Navigation is now handled by the HomeScreen/Wrapper logic based on authStatus
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile page', style: GoogleFonts.poppins()),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Stack(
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
                        image: const DecorationImage(
                          image: AssetImage(
                            'assets/profile_placeholder.png',
                          ), // Placeholder for user image
                          fit: BoxFit.cover,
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
                    initialValue: appState.mobileNumber != null
                        ? '+91 ${appState.mobileNumber}'
                        : '+91 8596857485',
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

                  const SizedBox(height: 100), // Space for the floating button
                ],
              ),
            ),
          ),

          // Fixed bottom button
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20.0, left: 20, right: 20),
              child: ElevatedButton(
                onPressed: () => _submitProfile(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _buttonGreen,
                  padding: const EdgeInsets.symmetric(vertical: 18.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  minimumSize: Size(MediaQuery.of(context).size.width, 50),
                ),
                child: Text(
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
      ),
    );
  }
}
