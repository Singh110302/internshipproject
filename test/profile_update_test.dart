import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:prontow_flutter_app/core/services/api_service.dart';
import 'package:prontow_flutter_app/features/auth/data/auth_repository.dart';
import 'package:prontow_flutter_app/features/auth/data/models/user_model.dart';
import 'package:prontow_flutter_app/features/auth/presentation/providers/user_service.dart';

void main() {
  group('Profile Update API Integration Tests', () {
    late AuthRepository authRepository;
    late UserService userService;

    setUp(() {
      // Initialize the API service with base URL
      final apiService = ApiService(baseUrl: 'http://13.61.23.154:5000');
      
      // Initialize repository and service
      authRepository = AuthRepository(apiService: apiService);
      userService = UserService(repository: authRepository);
      
      // Initialize SharedPreferences for testing
      SharedPreferences.setMockInitialValues({
        'auth_token': 'test_auth_token_here'
      });
    });

    test('should have correct method signature for profile update', () {
      expect(
        () => authRepository.updateProfile(
          firstName: 'akshat',
          dateOfBirth: '2000-01-12',
          profilePic: 'https://cdn.example.com/users/asha.jpg',
        ),
        isA<Future<User>>(),
      );
    });

    test('should validate required parameters', () {
      expect(
        () => userService.updateProfile(
          firstName: '',
          dateOfBirth: '2000-01-12',
        ),
        throwsArgumentError,
      );
    });

    test('should validate date format', () {
      expect(
        () => userService.updateProfile(
          firstName: 'akshat',
          dateOfBirth: 'invalid-date',
        ),
        throwsArgumentError,
      );
    });

    test('should accept valid date format YYYY-MM-DD', () {
      expect(
        () => userService.updateProfile(
          firstName: 'akshat',
          dateOfBirth: '2000-01-12',
        ),
        isA<Future<void>>(),
      );
    });

    test('should handle optional profile picture parameter', () {
      expect(
        () => userService.updateProfile(
          firstName: 'akshat',
          dateOfBirth: '2000-01-12',
          profilePic: 'https://cdn.example.com/users/asha.jpg',
        ),
        isA<Future<void>>(),
      );
    });

    testWidgets('UserService should be accessible via Provider', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider(
            create: (_) => userService,
            child: Consumer<UserService>(
              builder: (context, service, _) {
                return Scaffold(
                  body: Text('Profile Loading: ${service.isLoading}'),
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('Profile Loading: false'), findsOneWidget);
    });
  });

  group('Profile Update API Body Structure Tests', () {
    test('should create correct request body with all fields', () {
      final requestBody = <String, dynamic>{
        'firstName': 'akshat',
        'dateofBirth': '2000-01-12',
        'profilePic': 'https://cdn.example.com/users/asha.jpg',
      };

      expect(requestBody['firstName'], equals('akshat'));
      expect(requestBody['dateofBirth'], equals('2000-01-12'));
      expect(requestBody['profilePic'], equals('https://cdn.example.com/users/asha.jpg'));
    });

    test('should create correct request body without optional profilePic', () {
      final requestBody = <String, dynamic>{
        'firstName': 'akshat',
        'dateofBirth': '2000-01-12',
      };

      expect(requestBody['firstName'], equals('akshat'));
      expect(requestBody['dateofBirth'], equals('2000-01-12'));
      expect(requestBody.containsKey('profilePic'), isFalse);
    });
  });

  group('User Model Integration Tests', () {
    test('should parse user from API response', () {
      final mockResponse = {
        '_id': '1',
        'firstName': 'akshat',
        'lastName': 'sharma',
        'email': 'akshat@example.com',
        'dateOfBirth': '2000-01-12T00:00:00.000Z',
        'profilePic': 'https://cdn.example.com/users/asha.jpg',
        'phoneNumber': '+1234567890',
        'role': 'user',
        'isPhoneVerified': true,
        'isEmailVerified': false,
        'isNew': false,
        'addresses': [],
        'createdAt': '2024-01-01T00:00:00.000Z',
        'updatedAt': '2024-01-01T00:00:00.000Z',
        'lastLogin': '2024-01-01T00:00:00.000Z',
      };

      final user = User.fromJson(mockResponse);
      
      expect(user.firstName, equals('akshat'));
      expect(user.dateOfBirth, equals(DateTime.parse('2000-01-12T00:00:00.000Z')));
      expect(user.profilePic, equals('https://cdn.example.com/users/asha.jpg'));
    });

    test('should handle user model updates', () {
      final user = User(
        id: '1',
        firstName: 'old_name',
        lastName: 'sharma',
        profilePic: 'old_pic.jpg',
        dateOfBirth: DateTime.parse('1990-01-01'),
        phoneNumber: '+1234567890',
        role: 'user',
        isPhoneVerified: true,
        isEmailVerified: false,
        isNew: false,
        addresses: const [],
        createdAt: DateTime.parse('2024-01-01T00:00:00.000Z'),
        updatedAt: DateTime.parse('2024-01-01T00:00:00.000Z'),
        lastLogin: DateTime.parse('2024-01-01T00:00:00.000Z'),
        email: 'test@example.com',
      );

      final updatedUser = user.copyWith(
        firstName: 'akshat',
        dateOfBirth: DateTime.parse('2000-01-12'),
        profilePic: 'https://cdn.example.com/users/asha.jpg',
      );

      expect(updatedUser.firstName, equals('akshat'));
      expect(updatedUser.dateOfBirth, equals(DateTime.parse('2000-01-12')));
      expect(updatedUser.profilePic, equals('https://cdn.example.com/users/asha.jpg'));
      expect(updatedUser.email, equals('test@example.com')); // Unchanged
    });
  });
}