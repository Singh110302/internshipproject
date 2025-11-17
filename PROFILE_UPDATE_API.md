# Profile Update API Integration

## Overview
This document describes the integration of the profile update API with the following specifications:
- **Base URL**: `http://13.61.23.154:5000/api/profile`
- **Method**: PUT
- **Authentication**: Bearer Token required

## API Request Structure

### Request Body
```json
{
  "firstName": "akshat",
  "dateofBirth": "2000-01-12",
  "profilePic": "https://cdn.example.com/users/asha.jpg"
}
```

### Required Fields
- `firstName` (String): User's first name
- `dateofBirth` (String): Date in YYYY-MM-DD format

### Optional Fields
- `profilePic` (String): URL to the user's profile picture

## Implementation Details

### 1. Repository Layer (`AuthRepository`)

**File**: `lib/features/auth/data/auth_repository.dart`

**Method**: `updateProfile()`
```dart
Future<User> updateProfile({
  required String firstName,
  required String dateOfBirth,
  String? profilePic,
  String? token,
}) async
```

**Features**:
- ✅ Automatic token retrieval from SharedPreferences
- ✅ Proper request body formatting
- ✅ Comprehensive error handling
- ✅ Response validation and parsing
- ✅ Debug logging for troubleshooting

### 2. Service Layer (`UserService`)

**File**: `lib/features/auth/presentation/providers/user_service.dart`

**Method**: `updateProfile()`
```dart
Future<void> updateProfile({
  required String firstName,
  required String dateOfBirth,
  String? profilePic,
}) async
```

**Features**:
- ✅ Input validation (empty fields, date format)
- ✅ Loading state management
- ✅ Error handling with user-friendly messages
- ✅ Automatic UI notification via `notifyListeners()`
- ✅ Debug logging

### 3. Model Support (`User`)

**File**: `lib/features/auth/data/models/user_model.dart`

The existing `User` model already supports all required fields:
- ✅ `firstName` property
- ✅ `dateOfBirth` property  
- ✅ `profilePic` property
- ✅ JSON serialization/deserialization
- ✅ `copyWith()` method for updates

## Usage Examples

### 1. Using UserService (Recommended)
```dart
// Get the service from Provider
final userService = context.read<UserService>();

// Update profile
try {
  await userService.updateProfile(
    firstName: 'akshat',
    dateOfBirth: '2000-01-12',
    profilePic: 'https://cdn.example.com/users/asha.jpg', // Optional
  );
  
  // Success - UI will be automatically updated
  print('Profile updated successfully!');
} catch (e) {
  // Handle error - service provides user-friendly messages
  print('Error: $e');
}
```

### 2. Direct Repository Usage
```dart
// Initialize repository
final apiService = ApiService(baseUrl: 'http://13.61.23.154:5000');
final authRepository = AuthRepository(apiService: apiService);

// Update profile
try {
  final updatedUser = await authRepository.updateProfile(
    firstName: 'akshat',
    dateOfBirth: '2000-01-12',
    profilePic: 'https://cdn.example.com/users/asha.jpg',
  );
  
  print('Updated user: ${updatedUser.firstName}');
} catch (e) {
  print('Error: $e');
}
```

### 3. Widget Integration
```dart
class ProfileUpdateWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<UserService>(
      builder: (context, userService, child) {
        return ElevatedButton(
          onPressed: userService.isLoading ? null : () async {
            try {
              await userService.updateProfile(
                firstName: 'akshat',
                dateOfBirth: '2000-01-12',
                profilePic: 'https://cdn.example.com/users/asha.jpg',
              );
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profile updated!')),
              );
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error: $e')),
              );
            }
          },
          child: userService.isLoading
              ? const CircularProgressIndicator()
              : const Text('Update Profile'),
        );
      },
    );
  }
}
```

## Validation Rules

### Input Validation
1. **firstName**: Cannot be empty or whitespace-only
2. **dateOfBirth**: Must be valid YYYY-MM-DD format (e.g., "2000-01-12")
3. **profilePic**: Optional, but if provided must be a valid URL

### Error Handling
- ❌ Empty firstName → `ArgumentError: First name cannot be empty`
- ❌ Invalid date → `ArgumentError: Invalid date format. Use YYYY-MM-DD`
- ❌ No auth token → `Exception: Not authenticated. Please log in.`
- ❌ API error → `Exception: Error updating profile: [API message]`

## Response Structure

### Success Response
```json
{
  "status": true,
  "message": "Profile updated successfully",
  "data": {
    "id": "user_id",
    "firstName": "akshat",
    "lastName": "sharma",
    "email": "user@example.com",
    "dateOfBirth": "2000-01-12",
    "profilePic": "https://cdn.example.com/users/asha.jpg",
    "phoneNumber": "+1234567890",
    "address": "123 Main St",
    "createdAt": "2024-01-01T00:00:00.000Z"
  }
}
```

### Error Response
```json
{
  "status": false,
  "message": "Error message here"
}
```

## Testing

### Test File
- **Location**: `test/profile_update_test.dart`
- **Coverage**: Repository methods, service validation, model integration
- **Example Usage**: `profile_update_example.dart`

### Running Tests
```bash
flutter test test/profile_update_test.dart
```

## Integration Checklist

- ✅ API endpoint configuration (`/api/profile`)
- ✅ HTTP method (PUT)
- ✅ Request body structure (`firstName`, `dateofBirth`, `profilePic`)
- ✅ Bearer token authentication
- ✅ Response parsing and validation
- ✅ Error handling and user feedback
- ✅ Input validation (required fields, date format)
- ✅ State management integration
- ✅ Model compatibility
- ✅ Test coverage
- ✅ Usage examples and documentation

## Notes

1. **Date Format**: The API expects dates in `YYYY-MM-DD` format (ISO 8601 date format)
2. **Profile Picture**: Optional field - can be omitted from requests
3. **Authentication**: Automatically retrieves token from SharedPreferences if not provided
4. **State Management**: Uses Provider pattern with `ChangeNotifier` for reactive UI updates
5. **Error Messages**: Service layer provides user-friendly error messages for common issues

## Migration from Previous Implementation

If you were using the old `updateProfile` method, update your calls from:
```dart
// Old signature
await repository.updateProfile('akshat', '2000-01-12', token: token);
```

To:
```dart  
// New signature
await repository.updateProfile(
  firstName: 'akshat',
  dateOfBirth: '2000-01-12',
  profilePic: 'https://cdn.example.com/users/asha.jpg', // Optional
  token: token, // Optional - auto-retrieved if not provided
);
```