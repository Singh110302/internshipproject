import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'lib/core/services/api_service.dart';
import 'lib/features/auth/data/auth_repository.dart';
import 'lib/features/auth/presentation/providers/user_service.dart';

/// Example usage of the Profile Update API integration
/// 
/// This demonstrates how to use the updated profile API that supports:
/// - Base URL: http://13.61.23.154:5000/api/profile
/// - Method: PUT
/// - Body: { firstName, dateofBirth, profilePic (optional) }
/// - Response: Standard API response with user data
class ProfileUpdateExample extends StatefulWidget {
  const ProfileUpdateExample({super.key});

  @override
  State<ProfileUpdateExample> createState() => _ProfileUpdateExampleState();
}

class _ProfileUpdateExampleState extends State<ProfileUpdateExample> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _dateOfBirthController = TextEditingController();
  final _profilePicController = TextEditingController();

  @override
  void initState() {
    super.initState();
    
    // Example values from the API specification
    _firstNameController.text = 'akshat';
    _dateOfBirthController.text = '2000-01-12';
    _profilePicController.text = 'https://cdn.example.com/users/asha.jpg';
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _dateOfBirthController.dispose();
    _profilePicController.dispose();
    super.dispose();
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final userService = context.read<UserService>();
    
    try {
      await userService.updateProfile(
        firstName: _firstNameController.text.trim(),
        dateOfBirth: _dateOfBirthController.text.trim(),
        profilePic: _profilePicController.text.trim().isNotEmpty 
            ? _profilePicController.text.trim() 
            : null, // Optional parameter
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Update Example'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Update Profile API Example',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'API Endpoint: PUT /api/profile',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              
              // First Name Field
              TextFormField(
                controller: _firstNameController,
                decoration: const InputDecoration(
                  labelText: 'First Name *',
                  border: OutlineInputBorder(),
                  hintText: 'Enter your first name',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'First name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Date of Birth Field
              TextFormField(
                controller: _dateOfBirthController,
                decoration: const InputDecoration(
                  labelText: 'Date of Birth *',
                  border: OutlineInputBorder(),
                  hintText: 'YYYY-MM-DD format',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Date of birth is required';
                  }
                  try {
                    DateTime.parse(value);
                  } catch (_) {
                    return 'Invalid date format. Use YYYY-MM-DD';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Profile Picture Field (Optional)
              TextFormField(
                controller: _profilePicController,
                decoration: const InputDecoration(
                  labelText: 'Profile Picture URL (Optional)',
                  border: OutlineInputBorder(),
                  hintText: 'https://example.com/profile.jpg',
                ),
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    if (!Uri.tryParse(value)!.hasAbsolutePath == true) {
                      return 'Invalid URL format';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              
              // Update Button
              Consumer<UserService>(
                builder: (context, userService, child) {
                  return ElevatedButton(
                    onPressed: userService.isLoading ? null : _updateProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: userService.isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Update Profile',
                            style: TextStyle(fontSize: 16),
                          ),
                  );
                },
              ),
              const SizedBox(height: 16),
              
              // Current User Display
              Consumer<UserService>(
                builder: (context, userService, child) {
                  if (userService.user != null) {
                    final user = userService.user!;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Current Profile:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text('Name: ${user.firstName} ${user.lastName ?? ''}'),
                            Text('Date of Birth: ${user.dateOfBirth ?? 'Not set'}'),
                            Text('Profile Picture: ${user.profilePic ?? 'Not set'}'),
                            Text('Email: ${user.email}'),
                          ],
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              
              // API Documentation
              const SizedBox(height: 24),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'API Documentation:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text('• Base URL: http://13.61.23.154:5000/api/profile'),
                      Text('• Method: PUT'),
                      Text('• Headers: Authorization: Bearer <token>'),
                      Text('• Body: { firstName, dateofBirth, profilePic? }'),
                      Text('• Response: { status, message, data: User }'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Example usage in main.dart or widget tree:
/// 
/// ```dart
/// import 'package:provider/provider.dart';
/// 
/// void main() {
///   runApp(
///     MultiProvider(
///       providers: [
///         ChangeNotifierProvider(
///           create: (_) => UserService(
///             repository: AuthRepository(
///               apiService: ApiService(baseUrl: 'http://13.61.23.154:5000'),
///             ),
///           ),
///         ),
///       ],
///       child: MyApp(),
///     ),
///   );
/// }
/// 
/// class MyApp extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     return MaterialApp(
///       home: ProfileUpdateExample(),
///     );
///   }
/// }
/// ```

/// Direct API usage example:
void exampleDirectApiUsage() async {
  try {
    // Initialize API service
    final apiService = ApiService(baseUrl: 'http://13.61.23.154:5000');
    final authRepository = AuthRepository(apiService: apiService);
    
    // Update profile with the new API
    final updatedUser = await authRepository.updateProfile(
      firstName: 'akshat',
      dateOfBirth: '2000-01-12',
      profilePic: 'https://cdn.example.com/users/asha.jpg',
    );
    
    print('Profile updated successfully: ${updatedUser.firstName}');
  } catch (e) {
    print('Error updating profile: $e');
  }
}

/// Service layer usage example:
void exampleServiceUsage() async {
  try {
    // Initialize service
    final apiService = ApiService(baseUrl: 'http://13.61.23.154:5000');
    final authRepository = AuthRepository(apiService: apiService);
    final userService = UserService(repository: authRepository);
    
    // Update profile using service layer
    await userService.updateProfile(
      firstName: 'akshat',
      dateOfBirth: '2000-01-12',
      profilePic: 'https://cdn.example.com/users/asha.jpg', // Optional
    );
    
    print('Profile updated via service layer');
  } catch (e) {
    print('Service layer error: $e');
  }
}