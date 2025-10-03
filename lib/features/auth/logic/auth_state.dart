import 'package:equatable/equatable.dart';

enum AuthStatus {
  initializing,
  unauthenticated,
  otpSent,
  profileNeeded,
  authenticated,
}

class AuthState extends Equatable {
  const AuthState({
    required this.status,
    required this.mobileNumber,
    required this.isLoading,
    required this.errorMessage,
    required this.profile,
  });

  final AuthStatus status;
  final String mobileNumber;
  final bool isLoading;
  final String? errorMessage;
  final Map<String, String?> profile;

  factory AuthState.initial() {
    return AuthState(
      status: AuthStatus.initializing,
      mobileNumber: '',
      isLoading: false,
      errorMessage: null,
      profile: const {
        'firstName': null,
        'gender': null,
        'dob': null,
        'address': null,
      },
    );
  }

  AuthState copyWith({
    AuthStatus? status,
    String? mobileNumber,
    bool? isLoading,
    String? Function()? errorMessage,
    Map<String, String?>? profile,
  }) {
    return AuthState(
      status: status ?? this.status,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      profile: profile ?? this.profile,
    );
  }

  @override
  List<Object?> get props => [
    status,
    mobileNumber,
    isLoading,
    errorMessage,
    profile,
  ];
}
