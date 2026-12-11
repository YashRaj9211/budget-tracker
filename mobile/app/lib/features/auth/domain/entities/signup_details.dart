import 'package:equatable/equatable.dart';

/// What the sign-up form collects. The account is created only when these
/// are sent together with the emailed code.
final class SignupDetails extends Equatable {
  const SignupDetails({
    required this.name,
    required this.username,
    required this.email,
    required this.password,
    this.phone,
  });

  final String name;
  final String username;
  final String email;
  final String password;
  final String? phone;

  @override
  List<Object?> get props => [name, username, email, password, phone];
}
