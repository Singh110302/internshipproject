import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/state/app_state.dart';
import '../../../core/utils/profile_picture_helper.dart';
import '../../auth/presentation/providers/user_service.dart';

// Colors for Profile UI
const Color _buttonGreen = Color(0xFF1E7A2C);
const Color _labelColor = Color(0xFF4C4C4C);
const Color _fieldBorder = Color(0xFFBDBDBD);
const Color _fieldText = Color(0xFF2F2F2F);
const Color _backgroundColor = Color(0xFFF5F7FA);

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _dobController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  
  bool _isLoading = false;
  String? _errorMessage;
  String? _selectedImageAsset;
  File? _selectedImageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    
    // Initialize controllers with current profile data
    final appState = context.read<AppState>();
    final profile = appState.userProfile;
    
    _firstNameController = TextEditingController(
      text: profile['Name'] ?? '',
    );
    _dobController = TextEditingController(
      text: _formatDateForDisplay(profile['dob'] ?? '01/01/2025'),
    );
    _phoneController = TextEditingController(
      text: profile['phone'] ?? '+91 8596857485',
    );
    _emailController = TextEditingController(
      text: profile['email'] ?? 'user@gmail.com',
    );
    
    // Load saved profile image
    _loadSavedImage();
  }

  Future<void> _loadSavedImage() async {
    final savedImagePath = await ProfilePictureHelper.getCurrentProfilePicture();
    final isCapturedImage = await ProfilePictureHelper.isCapturedImage();
    
    if (mounted) {
      setState(() {
        if (isCapturedImage && savedImagePath.startsWith('/')) {
          // It's a file path from camera/gallery
          _selectedImageFile = File(savedImagePath);
          _selectedImageAsset = null;
        } else {
          // It's an asset path
          _selectedImageAsset = savedImagePath;
          _selectedImageFile = null;
        }
      });
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _dobController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String _formatDateForDisplay(String date) {
    // If date is already in DD/MM/YYYY format, return as is
    if (date.contains('/')) {
      return date;
    }
    // If date is in ISO format (YYYY-MM-DD), convert to DD/MM/YYYY
    try {
      final parsedDate = DateTime.parse(date);
      return '${parsedDate.day.toString().padLeft(2, '0')}/${parsedDate.month.toString().padLeft(2, '0')}/${parsedDate.year}';
    } catch (_) {
      return date;
    }
  }

  String _formatDateForApi(String displayDate) {
    // Convert from DD/MM/YYYY to YYYY-MM-DD
    try {
      final parts = displayDate.split('/');
      if (parts.length == 3) {
        final day = parts[0].padLeft(2, '0');
        final month = parts[1].padLeft(2, '0');
        final year = parts[2];
        return '$year-$month-$day';
      }
    } catch (_) {
      // If parsing fails, try to parse as-is
    }
    return displayDate;
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 20)),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _buttonGreen,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _dobController.text = '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    
    // Regular expression for email validation
    final emailRegExp = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    
    if (!emailRegExp.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    
    return null;
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    VoidCallback? onTap,
    Widget? suffixIcon,
    String? Function(String?)? validator,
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
          controller: controller,
          readOnly: readOnly,
          keyboardType: keyboardType,
          onTap: onTap,
          validator: validator ?? (value) {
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
            suffixIcon: suffixIcon,
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final firstName = _firstNameController.text.trim();
      final email = _emailController.text.trim();
      final dateOfBirth = _formatDateForApi(_dobController.text.trim());

      // Get token
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        throw Exception('Not authenticated. Please log in again.');
      }

      // Call the UserService to update profile
      final userService = context.read<UserService>();
      await userService.updateProfile(
        firstName: firstName,
        dateOfBirth: dateOfBirth,
      );

      // Save selected avatar (only if it's an asset, not a captured image)
      if (_selectedImageAsset != null && _selectedImageFile == null) {
        await ProfilePictureHelper.saveProfilePicture(_selectedImageAsset!);
      }
      // Note: Captured images (_selectedImageFile) are already saved when captured

      // Update AppState with new profile data
      if (mounted) {
        context.read<AppState>().updateUserProfile(
          firstName: firstName,
          dob: _dobController.text.trim(),
          phone: _phoneController.text.trim(),
        );

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Profile updated successfully!',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: _buttonGreen,
          ),
        );

        // Navigate back
        Navigator.of(context).pop();
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _errorMessage ?? 'Failed to update profile',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(
          'Edit Profile',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: Colors.black87,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  
                  // Profile Picture Section
                  Center(
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            GestureDetector(
                              onTap: _showImageSourceDialog,
                              child: Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: _buttonGreen.withOpacity(0.3),
                                    width: 3,
                                  ),
                                ),
                                child: ClipOval(
                                  child: _buildProfileImage(),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: _showImageSourceDialog,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(
                                    color: _buttonGreen,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: _showImageSourceDialog,
                          child: Text(
                            'Change Profile Picture',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: _buttonGreen,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 30),

                  // Form Fields
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        _buildTextField(
                          label: 'Name',
                          controller: _firstNameController,
                        ),
                        _buildTextField(
                          label: 'Email',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: _validateEmail,
                        ),
                        _buildTextField(
                          label: 'Date of Birth',
                          controller: _dobController,
                          readOnly: true,
                          onTap: _selectDate,
                          suffixIcon: const Icon(
                            Icons.calendar_today,
                            color: _buttonGreen,
                            size: 20,
                          ),
                        ),
                        _buildTextField(
                          label: 'Phone Number',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          readOnly: true,
                        ),
                      ],
                    ),
                  ),

                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: Colors.red.shade700,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: Colors.red.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 100), // Space for button
                ],
              ),
            ),
          ),

          // Fixed bottom button
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _updateProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _buttonGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.0),
                  ),
                  minimumSize: Size(MediaQuery.of(context).size.width, 50),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3.0,
                        ),
                      )
                    : Text(
                        'Save Changes',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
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

  Future<void> _showImageSourceDialog() async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Change Profile Picture',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: _buttonGreen),
                title: Text(
                  'Take Photo',
                  style: GoogleFonts.poppins(fontSize: 16),
                ),
                subtitle: Text(
                  'Use camera to capture new picture',
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImageFromCamera();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: _buttonGreen),
                title: Text(
                  'Choose from Gallery',
                  style: GoogleFonts.poppins(fontSize: 16),
                ),
                subtitle: Text(
                  'Select from your photos',
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImageFromGallery();
                },
              ),
              ListTile(
                leading: const Icon(Icons.account_circle, color: _buttonGreen),
                title: Text(
                  'Choose Avatar',
                  style: GoogleFonts.poppins(fontSize: 16),
                ),
                subtitle: Text(
                  'Select from predefined avatars',
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  _showAvatarSelection();
                },
              ),
              if ((_selectedImageAsset != null && _selectedImageAsset != 'assets/profile1.png') || _selectedImageFile != null)
                ListTile(
                  leading: const Icon(Icons.refresh, color: Colors.orange),
                  title: Text(
                    'Reset to Default',
                    style: GoogleFonts.poppins(fontSize: 16),
                  ),
                  onTap: () {
                    Navigator.of(context).pop();
                    _resetToDefault();
                  },
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(color: Colors.grey),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showAvatarSelection() async {
    final List<String> avatarAssets = [
      'assets/profile1.png',
      'assets/profile.png',
      'assets/g_logo1.png',
      'assets/g_logo2.png',
      'assets/prontowlogo.png',
    ];

    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Select Avatar',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Container(
            width: double.maxFinite,
            height: 300,
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: avatarAssets.length,
              itemBuilder: (context, index) {
                final asset = avatarAssets[index];
                final isSelected = _selectedImageAsset == asset;
                
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedImageAsset = asset;
                    });
                    Navigator.of(context).pop();
                    _saveSelectedAvatar(asset);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? _buttonGreen : Colors.grey.shade300,
                        width: isSelected ? 3 : 1,
                      ),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        asset,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.person,
                          size: 30,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(color: Colors.grey),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveSelectedAvatar(String asset) async {
    await ProfilePictureHelper.saveProfilePicture(asset);
    setState(() {
      _selectedImageAsset = asset;
      _selectedImageFile = null; // Clear captured image
    });
    _showSuccessMessage('Avatar updated successfully!');
  }

  void _resetToDefault() {
    setState(() {
      _selectedImageAsset = ProfilePictureHelper.getDefaultProfilePicture();
      _selectedImageFile = null; // Clear captured image
    });
    ProfilePictureHelper.resetToDefault();
    _showSuccessMessage('Reset to default avatar');
  }

  Future<void> _pickImageFromCamera() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 512,
        maxHeight: 512,
      );

      if (pickedFile != null) {
        final imageFile = File(pickedFile.path);
        
        // Save the image first
        await _saveCapturedImage(imageFile);
        
        // Then update the UI
        setState(() {
          _selectedImageFile = imageFile;
          _selectedImageAsset = null; // Clear asset selection
        });
        
        _showSuccessMessage('Profile picture updated from camera!');
      }
    } catch (e) {
      _showErrorMessage('Failed to capture image: ${e.toString()}');
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 512,
        maxHeight: 512,
      );

      if (pickedFile != null) {
        final imageFile = File(pickedFile.path);
        
        // Save the image first
        await _saveCapturedImage(imageFile);
        
        // Then update the UI
        setState(() {
          _selectedImageFile = imageFile;
          _selectedImageAsset = null; // Clear asset selection
        });
        
        _showSuccessMessage('Profile picture updated from gallery!');
      }
    } catch (e) {
      _showErrorMessage('Failed to select image: ${e.toString()}');
    }
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: _buttonGreen,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _saveCapturedImage(File imageFile) async {
    try {
      // Save the image file path using ProfilePictureHelper
      await ProfilePictureHelper.saveCapturedImage(imageFile.path);
      print('✅ Profile picture saved successfully: ${imageFile.path}');
    } catch (e) {
      print('❌ Error saving captured image: $e');
      _showErrorMessage('Failed to save profile picture');
      rethrow; // Re-throw so calling method can handle it
    }
  }

  Widget _buildProfileImage() {
    if (_selectedImageFile != null) {
      return Image.file(
        _selectedImageFile!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.person,
          size: 50,
          color: Colors.grey,
        ),
      );
    } else if (_selectedImageAsset != null) {
      return Image.asset(
        _selectedImageAsset!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.person,
          size: 50,
          color: Colors.grey,
        ),
      );
    } else {
      return Image.asset(
        'assets/profile1.png',
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.person,
          size: 50,
          color: Colors.grey,
        ),
      );
    }
  }
}
