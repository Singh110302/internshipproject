import 'package:flutter/foundation.dart';

@immutable
class User {
  final String id;
  final String firstName;
  final String lastName;
  final String profilePic;
  final DateTime? dateOfBirth;
  final String phoneNumber;
  final String role;
  final bool isPhoneVerified;
  final bool isEmailVerified;
  final bool isNew;
  final List<String> addresses;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime lastLogin;
  final String email;
  final int? otp;
  final DateTime? otpExpiresAt;

  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.profilePic,
    required this.dateOfBirth,
    required this.phoneNumber,
    required this.role,
    required this.isPhoneVerified,
    required this.isEmailVerified,
    required this.isNew,
    required this.addresses,
    required this.createdAt,
    required this.updatedAt,
    required this.lastLogin,
    required this.email,
    this.otp,
    this.otpExpiresAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] as String,
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      profilePic: json['profilePic'] as String? ?? '',
      dateOfBirth: json['dateofBirth'] == null 
          ? null 
          : DateTime.parse(json['dateofBirth'] as String),
      phoneNumber: json['phoneNumber'] as String,
      role: json['role'] as String,
      isPhoneVerified: json['isPhoneVerified'] as bool,
      isEmailVerified: json['isEmailVerified'] as bool,
      isNew: json['isNew'] as bool,
      addresses: (json['addresses'] as List).map((e) => e as String).toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      lastLogin: DateTime.parse(json['lastLogin'] as String),
      email: json['email'] as String? ?? '',
      otp: json['otp'] == null ? null : (json['otp'] as num).toInt(),
      otpExpiresAt: json['otpExpiresAt'] == null ? null : DateTime.parse(json['otpExpiresAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'firstName': firstName,
        'lastName': lastName,
        'profilePic': profilePic,
        'dateofBirth': dateOfBirth?.toIso8601String(),
        'phoneNumber': phoneNumber,
        'role': role,
        'isPhoneVerified': isPhoneVerified,
        'isEmailVerified': isEmailVerified,
        'isNew': isNew,
        'addresses': addresses,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'lastLogin': lastLogin.toIso8601String(),
        'email': email,
        'otp': otp,
        'otpExpiresAt': otpExpiresAt?.toIso8601String(),
      };

  /// Creates a copy of this User with the given fields replaced with new values.
  User copyWith({
    String? firstName,
    String? lastName,
    String? profilePic,
    DateTime? dateOfBirth,
    String? email,
  }) {
    return User(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      profilePic: profilePic ?? this.profilePic,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      phoneNumber: phoneNumber,
      role: role,
      isPhoneVerified: isPhoneVerified,
      isEmailVerified: isEmailVerified,
      isNew: isNew,
      addresses: addresses,
      createdAt: createdAt,
      updatedAt: updatedAt,
      lastLogin: lastLogin,
      email: email ?? this.email,
      otp: otp,
      otpExpiresAt: otpExpiresAt,
    );
  }
}