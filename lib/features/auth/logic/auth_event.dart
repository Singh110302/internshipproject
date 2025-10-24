import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthAppStarted extends AuthEvent {
  const AuthAppStarted();
}

class AuthSplashCompleted extends AuthEvent {
  const AuthSplashCompleted();
}

class AuthMobileNumberChanged extends AuthEvent {
  const AuthMobileNumberChanged(this.mobileNumber);

  final String mobileNumber;

  @override
  List<Object?> get props => [mobileNumber];
}

class AuthRequestOtp extends AuthEvent {
  const AuthRequestOtp();
}

class AuthEditMobileRequested extends AuthEvent {
  const AuthEditMobileRequested();
}

class AuthVerifyOtp extends AuthEvent {
  const AuthVerifyOtp(this.otp);

  final String otp;

  @override
  List<Object?> get props => [otp];
}

class AuthProfileSubmitted extends AuthEvent {
  const AuthProfileSubmitted({
    required this.firstName,
    required this.gender,
    required this.dob,
    required this.address,
  });

  final String firstName;
  final String gender;
  final String dob;
  final String address;

  @override
  List<Object?> get props => [firstName, gender, dob, address];
}
